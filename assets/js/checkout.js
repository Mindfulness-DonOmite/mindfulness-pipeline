function initCheckoutButtons() {
  const msg = document.getElementById("buyMsg");
  const selector = '[data-checkout-button="true"]';

  function trackCheckout(productSlug) {
    if (typeof gtag === "function") {
      gtag("event", "buy_button_click", {
        product_slug: productSlug
      });

      gtag("event", "begin_checkout", {
        product_slug: productSlug
      });
    }

    if (typeof fbq === "function") {
      fbq("track", "InitiateCheckout");
    }
  }

  document.addEventListener("click", async function (event) {
    const btn = event.target.closest(selector);

    if (!btn) {
      return;
    }

    event.preventDefault();

    const productSlug = btn.dataset.productSlug || "workplace-trauma-book";
    const buttonText = (btn.textContent || btn.value || "").trim();

    console.log("Checkout click", {
      productSlug: productSlug,
      buttonText: buttonText
    });

    btn.disabled = true;

    if (msg) {
      msg.textContent = "Starting secure checkout...";
    }

    try {
      trackCheckout(productSlug);

      const response = await fetch("/create-checkout-session.cfm", {
        method: "POST",
        headers: {
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          productSlug: productSlug
        })
      });

      const responseText = await response.text();
      let data = {};

      try {
        data = responseText ? JSON.parse(responseText) : {};
      } catch (parseError) {
        throw new Error("Checkout returned an invalid response.");
      }

      if (!response.ok || !data.url) {
        throw new Error(data.message || "Unable to start checkout.");
      }

      console.log("Checkout redirect", {
        productSlug: productSlug,
        url: data.url
      });

      window.location.href = data.url;
    } catch (err) {
      console.error("Checkout failed", err);

      if (msg) {
        msg.textContent = err.message || "Checkout failed.";
      }

      btn.disabled = false;
    }
  });
}

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", initCheckoutButtons);
} else {
  initCheckoutButtons();
}
