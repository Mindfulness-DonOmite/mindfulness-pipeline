<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfinclude template="../includes/admin-guard.cfm">

<cfparam name="url.id" default="">
<cfset requestedProductId = trim(url.id)>
<cfset productId = len(requestedProductId) ? val(requestedProductId) : 0>

<cfif len(requestedProductId) AND (!isNumeric(requestedProductId) OR productId LTE 0 OR productId NEQ int(productId))>
  <cfheader statuscode="400" statustext="Bad Request">
  <cfoutput>Invalid product ID.</cfoutput>
  <cfabort>
</cfif>

<cfset product = { ProductID = 0, Name = "", Slug = "", Description = "", PriceCents = 0, Currency = "usd", StripePriceID = "", ProductType = "ebook", IsActive = 1, ImagePath = "", DownloadFilePath = "", LandingPageUrl = "" }>

<cftry>
  <cfset productService = new app.services.ProductService(config = application.app.config)>
  <cfif productId GT 0>
    <cfset qProduct = productService.getById(productId)>
    <cfif qProduct.recordCount EQ 0>
      <cfheader statuscode="404" statustext="Not Found">
      <cfoutput>Product not found.</cfoutput>
      <cfabort>
    </cfif>
    <cfset product = {
      ProductID = qProduct.ProductID[1],
      Name = qProduct.Name[1],
      Slug = qProduct.Slug[1],
      Description = qProduct.Description[1],
      PriceCents = qProduct.PriceCents[1],
      Currency = qProduct.Currency[1],
      StripePriceID = qProduct.StripePriceID[1],
      ProductType = qProduct.ProductType[1],
      IsActive = qProduct.IsActive[1],
      ImagePath = qProduct.ImagePath[1],
      DownloadFilePath = qProduct.DownloadFilePath[1],
      LandingPageUrl = qProduct.LandingPageUrl[1]
    }>
  </cfif>
  <cfcatch>
    <cfheader statuscode="500" statustext="Configuration Error">
    <cfoutput>Product admin is not configured.</cfoutput>
    <cfabort>
  </cfcatch>
</cftry>

<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <title><cfoutput>#productId GT 0 ? "Edit Product" : "New Product"#</cfoutput></title>
  <style>
    body { font-family: Arial, sans-serif; margin: 2rem; background: #f7f7f7; color: #222; }
    label { display: block; font-weight: bold; margin-top: 1rem; }
    input, select, textarea { box-sizing: border-box; width: 100%; max-width: 900px; padding: .6rem; }
    textarea { min-height: 180px; font-family: Consolas, monospace; }
    .checkbox { width: auto; }
    .actions { margin-top: 1.5rem; }
  </style>
</head>
<body>
  <cfoutput>
    <p><a href="/admin/products.cfm">Back to products</a> | <a href="/">View Site</a> | <a href="/admin/logout.cfm">Log Out</a></p>
    <h1>#productId GT 0 ? "Edit Product" : "New Product"#</h1>

    <form method="post" action="/admin/product-save.cfm">
      <input type="hidden" name="csrfToken" value="#encodeForHTMLAttribute(session.articleAdminCsrfToken)#">
      <input type="hidden" name="productId" value="#encodeForHTMLAttribute(product.ProductID)#">

      <label for="name">Name</label>
      <input id="name" name="name" maxlength="255" required value="#encodeForHTMLAttribute(product.Name)#">

      <label for="slug">Slug</label>
      <input id="slug" name="slug" maxlength="180" required pattern="[a-z0-9]+(-[a-z0-9]+)*" value="#encodeForHTMLAttribute(product.Slug)#">

      <label for="description">Description</label>
      <textarea id="description" name="description">#encodeForHTML(product.Description)#</textarea>

      <label for="priceCents">Price Cents</label>
      <input id="priceCents" name="priceCents" type="number" min="0" step="1" required value="#encodeForHTMLAttribute(product.PriceCents)#">

      <label for="currency">Currency</label>
      <input id="currency" name="currency" maxlength="3" required value="#encodeForHTMLAttribute(lCase(product.Currency))#">

      <label for="stripePriceId">Stripe Price ID</label>
      <input id="stripePriceId" name="stripePriceId" maxlength="255" required value="#encodeForHTMLAttribute(product.StripePriceID)#">

      <label for="productType">Product Type</label>
      <select id="productType" name="productType">
        <cfloop list="ebook,audio,course,physical,service,other" index="typeOption">
          <option value="#typeOption#" #product.ProductType EQ typeOption ? "selected" : ""#>#encodeForHTML(typeOption)#</option>
        </cfloop>
      </select>

      <label><input class="checkbox" type="checkbox" name="isActive" value="1" #product.IsActive ? "checked" : ""#> Active</label>

      <label for="imagePath">Image Path</label>
      <input id="imagePath" name="imagePath" maxlength="500" value="#encodeForHTMLAttribute(product.ImagePath)#">

      <label for="downloadFilePath">Download File Path</label>
      <input id="downloadFilePath" name="downloadFilePath" maxlength="500" value="#encodeForHTMLAttribute(product.DownloadFilePath)#">

      <label for="landingPageUrl">Landing Page URL</label>
      <input id="landingPageUrl" name="landingPageUrl" maxlength="500" value="#encodeForHTMLAttribute(product.LandingPageUrl)#">

      <div class="actions">
        <button type="submit">Save Product</button>
      </div>
    </form>
  </cfoutput>
</body>
</html>
