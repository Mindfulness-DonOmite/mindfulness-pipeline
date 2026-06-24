import csv
import os
import sys
import hashlib
from typing import Dict, Any, Optional

from dotenv import load_dotenv
load_dotenv()


import pyodbc
from ftplib import FTP_TLS, error_perm
import uuid

def new_product_id() -> str:
    # 32-char hex, no dashes (safe for varchar PK)
    return uuid.uuid4().hex

def filename_only(path_or_url: str) -> str:
    # works for local paths and URLs
    base = path_or_url.split("?")[0].split("#")[0]
    return os.path.basename(base)



def env(name: str, required: bool = True) -> str:
    v = os.getenv(name)
    if required and not v:
        raise RuntimeError(f"Missing required environment variable: {name}")
    return v or ""


def sha1_text(s: str) -> str:
    return hashlib.sha1(s.encode("utf-8")).hexdigest()


def ftps_upload(local_path: str, remote_dir: str) -> str:
    import os
    import ssl
    import socket
    import shutil
    from ftplib import FTP_TLS, error_perm

    host = env("SFTP_HOST")
    port = int(env("SFTP_PORT") or "990")
    user = env("SFTP_USER")
    pwd  = env("SFTP_PASS")

    filename = os.path.basename(local_path)
    remote_dir = remote_dir.replace("\\", "/").rstrip("/")
    remote_path = f"{remote_dir}/{filename}"

    # SSL context (disable verification for hosted FTPS)
    ctx = ssl.create_default_context()
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE

    ftps = FTP_TLS(context=ctx, timeout=60)
    ftps.encoding = "utf-8"

    # ----- Implicit FTPS connect -----
    raw_sock = socket.create_connection((host, port), timeout=120)
    ftps.sock = ctx.wrap_socket(raw_sock, server_hostname=host)
    ftps.af = ftps.sock.family
    ftps.file = ftps.sock.makefile("r", encoding=ftps.encoding)

    ftps.host = host
    ftps.port = port

    ftps.welcome = ftps.getresp()
    ftps.login(user=user, passwd=pwd)
    ftps.prot_p()

    # Passive mode (most stable)
    ftps.set_pasv(True)

    # Ensure remote directory exists
    def ensure_dir(path: str):
        parts = [p for p in path.split("/") if p]
        cur = ""
        for p in parts:
            cur += "/" + p
            try:
                ftps.cwd(cur)
            except error_perm:
                try:
                    ftps.mkd(cur)
                except error_perm:
                    pass
                ftps.cwd(cur)

    ensure_dir(remote_dir)

    # ---- Upload WITHOUT SSL unwrap ----
    conn = ftps.transfercmd(f"STOR {filename}")
    try:
        with open(local_path, "rb") as f:
            shutil.copyfileobj(f, conn, length=64 * 1024)
    finally:
        try:
            conn.close()
        except Exception:
            pass
    try:
        ftps.voidresp()
    except TimeoutError:
    # Some servers complete the transfer but fail to send final response in time.
    # We'll treat this as success and move on.
        pass


    try:
        ftps.quit()
    except Exception:
        ftps.close()

    return remote_path


def create_or_get_stripe(*, slug: str, title: str, description: str, asset_url: str,
                         price_cents: int, currency: str, length_minutes: int,
                         existing: dict | None) -> dict:
    import stripe

    # 1) If DB already has Stripe product, reuse it
    product_id = (existing or {}).get("stripe_product_id") or None
    if product_id:
        # Update product to keep Stripe in sync with latest title/metadata
        product = stripe.Product.modify(
            product_id,
            name=title,
            description=description or None,
            metadata={
                "type": "mindfulness_reset",
                "slug": slug,
                "asset_url": asset_url,
                "length_minutes": str(length_minutes),
            }
        )
    else:
        # Create product (no idempotency key needed now that DB is the guardrail)
        product = stripe.Product.create(
            name=title,
            description=description or None,
            metadata={
                "type": "mindfulness_reset",
                "slug": slug,
                "asset_url": asset_url,
                "length_minutes": str(length_minutes),
            }
        )

    # 2) Decide whether we can reuse existing price
    reuse_price = False
    existing_price_id = (existing or {}).get("stripe_price_id") or None
    existing_price_cents = (existing or {}).get("price_cents")
    existing_currency = (existing or {}).get("currency")

    if existing_price_id and existing_price_cents == price_cents and (existing_currency or "").lower() == currency.lower():
        reuse_price = True

    if reuse_price:
        price = stripe.Price.retrieve(existing_price_id)
    else:
        price = stripe.Price.create(
            product=product.id,
            unit_amount=price_cents,
            currency=currency.lower(),
        )

    # 3) Decide whether we can reuse existing Payment Link
    existing_pl = (existing or {}).get("stripe_payment_link") or None
    reuse_pl = bool(existing_pl) and reuse_price

    if reuse_pl:
        payment_link_url = existing_pl
    else:
        pl = stripe.PaymentLink.create(
            line_items=[{"price": price.id, "quantity": 1}],
            metadata={"type": "mindfulness_reset", "slug": slug},
        )
        payment_link_url = pl.url

    return {
        "product_id": product.id,
        "price_id": price.id,
        "payment_link": payment_link_url,
    }



def upsert_sql(row: Dict[str, Any]) -> None:
    """
    Upserts dbo.Products using Slug as the stable key.
    Generates ProductID (varchar) on insert.
    Requires FileName (NOT NULL) so we set it from the uploaded asset filename.
    """
    conn = pyodbc.connect(env("SQLSERVER_CONNSTR"))
    try:
        cur = conn.cursor()

        # Get CategoryID for mindfulness-resets
        cur.execute(
            "SELECT TOP 1 CategoryID FROM dbo.Categories WHERE CategorySlug = ?",
            "mindfulness-resets",
        )
        cat = cur.fetchone()
        if not cat:
            raise RuntimeError("Category 'mindfulness-resets' not found. Create it in dbo.Categories first.")
        category_id = int(cat[0])

        file_name = filename_only(row["asset_url"])  # e.g., test.mp3

        cur.execute(
            """
            MERGE dbo.Products AS tgt
            USING (SELECT ? AS Slug) AS src
              ON tgt.Slug = src.Slug
            WHEN MATCHED THEN
              UPDATE SET
                ProductName       = ?,
                Description       = ?,
                PriceCents        = ?,
                CategoryID        = ?,
                IsActive          = 1,
                DateUpdated       = SYSUTCDATETIME(),
                FileName          = ?,
                Type              = 'digital',
                IsAffiliate       = 0,
                AssetUrl          = ?,
                LengthMinutes     = ?,
                StripePaymentLink = ?,
                StripeProductId   = ?,
                StripePriceId     = ?
            WHEN NOT MATCHED THEN
              INSERT (
                ProductID, Slug,
                ProductName, FileName, Description, PriceCents,
                IsActive, DateCreated, DateUpdated,
                Type, IsAffiliate,
                CategoryID,
                AssetUrl, LengthMinutes,
                StripePaymentLink, StripeProductId, StripePriceId
              )
              VALUES (
                ?, ?,
                ?, ?, ?, ?,
                1, SYSUTCDATETIME(), SYSUTCDATETIME(),
                'digital', 0,
                ?,
                ?, ?,
                ?, ?, ?
              );
            """,
            # MATCH key
            row["slug"],

            # UPDATE values
            row["title"],
            row["description"],
            row["price_cents"],
            category_id,
            file_name,
            row["asset_url"],
            row["length_minutes"],
            row["payment_link_url"],
            row["stripe_product_id"],
            row["stripe_price_id"],

            # INSERT values
            new_product_id(),      # ProductID (varchar)
            row["slug"],
            row["title"],
            file_name,
            row["description"],
            row["price_cents"],
            category_id,
            row["asset_url"],
            row["length_minutes"],
            row["payment_link_url"],
            row["stripe_product_id"],
            row["stripe_price_id"],
        )

        conn.commit()
    finally:
        conn.close()


def get_existing_reset_by_slug(slug: str) -> dict | None:
    import pyodbc
    cn = pyodbc.connect(env("SQLSERVER_CONNSTR"))
    try:
        cur = cn.cursor()
        cur.execute("""
            SELECT TOP 1
                Slug,
                AssetURL,
                StripeProductId,
                StripePriceId,
                StripePaymentLink,
                PriceCents,
                Currency
            FROM dbo.MindfulnessReset
            WHERE Slug = ?
        """, slug)
        row = cur.fetchone()
        if not row:
            return None
        return {
            "slug": row[0],
            "asset_url": row[1],
            "stripe_product_id": row[2],
            "stripe_price_id": row[3],
            "stripe_payment_link": row[4],
            "price_cents": int(row[5]) if row[5] is not None else None,
            "currency": (row[6] or "").lower() if row[6] is not None else None,
        }
    finally:
        cn.close()

def slugify(title: str) -> str:
    # stable slug for idempotency
    base = title.strip().lower()
    out = []
    for ch in base:
        out.append(ch if ch.isalnum() else "-")
    slug = "".join(out)
    while "--" in slug:
        slug = slug.replace("--", "-")
    slug = slug.strip("-")
    return slug[:180]


def main(csv_file: str, force_upload: bool = False):

    import stripe
    stripe.api_key = env("STRIPE_SECRET_KEY")
    print("JOB STARTED")
    print("Working directory:", os.getcwd())
    print("CSV:", csv_file)

    if not os.path.exists(csv_file):
        print("ERROR: CSV not found:", csv_file)
        return 2

    with open(csv_file, newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        rows = list(reader)

    print("Rows:", len(rows))
    if not rows:
        print("Nothing to do.")
        return 0

    for i, r in enumerate(rows, start=1):
        title = (r.get("title") or "").strip()
        description = (r.get("description") or "").strip()
        length_minutes = int((r.get("length_minutes") or "0").strip())
        price_cents = int((r.get("price_cents") or "0").strip())
        currency = (r.get("currency") or "usd").strip().lower()
        source_file = (r.get("source_file") or "").strip()

        if not title:
            raise ValueError(f"Row {i}: missing title")
        if length_minutes <= 0:
            raise ValueError(f"Row {i}: length_minutes must be > 0")
        if price_cents <= 0:
            raise ValueError(f"Row {i}: price_cents must be > 0")
        if not source_file or not os.path.exists(source_file):
            raise FileNotFoundError(f"Row {i}: source_file not found: {source_file}")

        slug = slugify(title)

        filename = os.path.basename(source_file)
        expected_asset_url = f"{env('PUBLIC_ASSET_BASEURL')}/{filename}"
        existing = get_existing_reset_by_slug(slug)


        print(f"\n== Row {i}: {title} ==")



    filename = os.path.basename(source_file)
    expected_asset_url = f"{env('PUBLIC_ASSET_BASEURL').rstrip('/')}/{filename}"

    existing = get_existing_reset_by_slug(slug)

    if (not force_upload) and existing and (existing.get("asset_url") or "").strip().lower() == expected_asset_url.strip().lower():
        print("Skipping upload (already uploaded).")
        asset_url = expected_asset_url
    else:
        if force_upload:
            print("Force upload enabled; uploading asset...")
        else:
            print("Uploading asset...")
        ftps_upload(source_file, env("SFTP_REMOTE_DIR"))
        asset_url = expected_asset_url


    # 🔹 LOOK UP EXISTING RECORD FIRST
    existing = get_existing_reset_by_slug(slug)
    # 🔹 CREATE OR REUSE STRIPE OBJECTS
    stripe_ids = create_or_get_stripe(
        slug=slug,
        title=title,
        description=description,
        asset_url=asset_url,
        price_cents=price_cents,
        currency=currency,
        length_minutes=length_minutes,
        existing=existing,
        )

    print("Stripe product:", stripe_ids["product_id"])
    print("Stripe price:  ", stripe_ids["price_id"])
    print("Pay link:      ", stripe_ids["payment_link"])
    print("Upserting database...")
    upsert_sql({
            "slug": slug,
            "title": title,
            "description": description,
            "length_minutes": length_minutes,
            "asset_url": asset_url,
            "stripe_product_id": stripe_ids["product_id"],
            "stripe_price_id": stripe_ids["price_id"],
            "payment_link_url": stripe_ids["payment_link"],
            "price_cents": price_cents,
            "currency": currency
        })
    print("DB done.")

    print("\nJOB COMPLETE")
    return 0


if __name__ == "__main__":
    import argparse

    p = argparse.ArgumentParser(description="Mindfulness reset pipeline")
    p.add_argument("csv_file", help="Path to resets.csv")
    p.add_argument("--force-upload", action="store_true", help="Always upload the asset even if DB matches")
    args = p.parse_args()

    raise SystemExit(main(args.csv_file, force_upload=args.force_upload))

