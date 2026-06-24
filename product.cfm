<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfsetting showdebugoutput="false">

<cfparam name="url.slug" default="">
<cfset slug = lCase(trim(url.slug))>

<cfif !reFind("^[a-z0-9]+(?:-[a-z0-9]+)*$", slug) OR len(slug) GT 180>
  <cfheader statuscode="400" statustext="Bad Request">
  <cfoutput>Invalid product slug.</cfoutput>
  <cfabort>
</cfif>

<cftry>
  <cfset productService = new app.services.ProductService(config = application.app.config)>
  <cfset product = productService.getActiveBySlug(slug)>
  <cfcatch>
    <cfheader statuscode="500" statustext="Configuration Error">
    <cfoutput>Store is not configured.</cfoutput>
    <cfabort>
  </cfcatch>
</cftry>

<cfif product.recordCount EQ 0>
  <cfheader statuscode="404" statustext="Not Found">
  <cfoutput>Product not found.</cfoutput>
  <cfabort>
</cfif>

<cfset siteUrl = application.app.config.siteUrl ?: "http://localhost">
<cfset canonicalUrl = siteUrl & "/product.cfm?slug=" & product.Slug[1]>
<cfset encodedDescription = encodeForHTML(product.Description[1] ?: "")>
<cfset normalizedDescription = replace(replace(encodedDescription, chr(13) & chr(10), chr(10), "all"), chr(13), chr(10), "all")>
<cfset renderedDescription = len(trim(normalizedDescription)) ? "<p>" & reReplace(reReplace(trim(normalizedDescription), chr(10) & "{2,}", "</p><p>", "all"), chr(10), "<br>", "all") & "</p>" : "">

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><cfoutput>#encodeForHTML(product.Name[1])#</cfoutput> | MindfulnessPTSD.com</title>
  <link rel="canonical" href="<cfoutput>#encodeForHTMLAttribute(canonicalUrl)#</cfoutput>">
  <link rel="stylesheet" href="/assets/css/site.css?v=20260330a">
  <link rel="stylesheet" href="/assets/css/index-home.css?v=20260330a">
</head>
<body class="home-page">
<cfinclude template="includes/analytics.cfm">
<cfinclude template="includes/header.cfm">

<main>
  <article class="section">
    <div class="container">
      <cfoutput>
        <cfif len(trim(product.ImagePath[1] ?: ""))>
          <p><img src="#encodeForHTMLAttribute(product.ImagePath[1])#" alt="#encodeForHTMLAttribute(product.Name[1])#" style="max-width:260px;height:auto;"></p>
        </cfif>

        <h1>#encodeForHTML(product.Name[1])#</h1>
        <p><strong>#encodeForHTML(productService.formatPrice(product.PriceCents[1], product.Currency[1]))#</strong></p>

        <cfif len(renderedDescription)>
          #renderedDescription#
        </cfif>

        <p><button id="buyBtn" type="button" data-checkout-button="true" data-product-slug="#encodeForHTMLAttribute(product.Slug[1])#">Buy Now</button></p>
        <div id="buyMsg"></div>
      </cfoutput>
    </div>
  </article>
</main>

<script src="/assets/js/checkout.js"></script>
<cfinclude template="includes/footer.cfm">
</body>
</html>
