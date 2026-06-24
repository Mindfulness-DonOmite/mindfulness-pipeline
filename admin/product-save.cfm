<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfinclude template="../includes/admin-guard.cfm">

<cfif cgi.request_method NEQ "POST">
  <cfheader statuscode="405" statustext="Method Not Allowed">
  <cfoutput>POST required.</cfoutput>
  <cfabort>
</cfif>

<cfparam name="form.csrfToken" default="">
<cfif NOT structKeyExists(session, "articleAdminCsrfToken") OR NOT len(session.articleAdminCsrfToken) OR trim(form.csrfToken) NEQ session.articleAdminCsrfToken>
  <cfheader statuscode="403" statustext="Forbidden">
  <cfoutput>Invalid CSRF token.</cfoutput>
  <cfabort>
</cfif>

<cfparam name="form.productId" default="0">
<cfparam name="form.name" default="">
<cfparam name="form.slug" default="">
<cfparam name="form.description" default="">
<cfparam name="form.priceCents" default="">
<cfparam name="form.currency" default="usd">
<cfparam name="form.stripePriceId" default="">
<cfparam name="form.productType" default="">
<cfparam name="form.isActive" default="0">
<cfparam name="form.imagePath" default="">
<cfparam name="form.downloadFilePath" default="">
<cfparam name="form.landingPageUrl" default="">

<cfset productId = val(form.productId)>
<cfset name = trim(form.name)>
<cfset slug = lCase(trim(form.slug))>
<cfset description = trim(form.description)>
<cfset priceCents = val(form.priceCents)>
<cfset currency = lCase(trim(form.currency))>
<cfset stripePriceId = trim(form.stripePriceId)>
<cfset productType = lCase(trim(form.productType))>
<cfset isActive = (structKeyExists(form, "isActive") AND form.isActive EQ "1") ? 1 : 0>
<cfset imagePath = trim(form.imagePath)>
<cfset downloadFilePath = trim(form.downloadFilePath)>
<cfset landingPageUrl = trim(form.landingPageUrl)>
<cfset errors = []>
<cfset allowedProductTypes = "ebook,audio,course,physical,service,other">

<cfif len(trim(form.productId)) AND (!isNumeric(form.productId) OR productId LT 0 OR productId NEQ int(productId))>
  <cfset arrayAppend(errors, "ProductID must be an integer.")>
</cfif>
<cfif NOT len(name) OR len(name) GT 255>
  <cfset arrayAppend(errors, "Name is required and must be 255 characters or fewer.")>
</cfif>
<cfif NOT len(slug) OR len(slug) GT 180 OR !reFind("^[a-z0-9]+(?:-[a-z0-9]+)*$", slug)>
  <cfset arrayAppend(errors, "Slug is required and may contain only lowercase letters, numbers, and hyphens.")>
</cfif>
<cfif NOT len(trim(form.priceCents)) OR !isNumeric(form.priceCents) OR priceCents LT 0 OR priceCents NEQ int(priceCents)>
  <cfset arrayAppend(errors, "PriceCents is required and must be an integer greater than or equal to 0.")>
</cfif>
<cfif NOT reFind("^[a-z]{3}$", currency)>
  <cfset arrayAppend(errors, "Currency must be three lowercase letters.")>
</cfif>
<cfif NOT len(stripePriceId) OR len(stripePriceId) GT 255>
  <cfset arrayAppend(errors, "Stripe price ID is required and must be 255 characters or fewer.")>
</cfif>
<cfif NOT listFind(allowedProductTypes, productType)>
  <cfset arrayAppend(errors, "Product type must be one of: #allowedProductTypes#.")>
</cfif>
<cfif len(imagePath) GT 500>
  <cfset arrayAppend(errors, "Image path must be 500 characters or fewer.")>
<cfelseif len(imagePath) AND (left(imagePath, 8) NEQ "/assets/" OR left(imagePath, 2) EQ "//" OR find("\", imagePath) OR findNoCase("javascript:", imagePath) OR findNoCase("http://", imagePath) OR findNoCase("https://", imagePath))>
  <cfset arrayAppend(errors, "Image path must be a safe /assets/ path.")>
</cfif>
<cfif len(downloadFilePath) GT 500>
  <cfset arrayAppend(errors, "Download file path must be 500 characters or fewer.")>
<cfelseif len(downloadFilePath) AND (
  left(downloadFilePath, 1) EQ "/" OR
  left(downloadFilePath, 1) EQ "\" OR
  find("\", downloadFilePath) OR
  find(":", downloadFilePath) OR
  find("//", downloadFilePath) OR
  findNoCase("javascript:", downloadFilePath) OR
  findNoCase("http://", downloadFilePath) OR
  findNoCase("https://", downloadFilePath) OR
  listFind(downloadFilePath, "..", "/")
)>
  <cfset arrayAppend(errors, "Download file path must be a safe relative private-download path.")>
</cfif>
<cfif len(landingPageUrl) GT 500>
  <cfset arrayAppend(errors, "Landing page URL must be 500 characters or fewer.")>
<cfelseif len(landingPageUrl) AND (left(landingPageUrl, 1) NEQ "/" OR left(landingPageUrl, 2) EQ "//" OR find("\", landingPageUrl) OR findNoCase("javascript:", landingPageUrl) OR findNoCase("http://", landingPageUrl) OR findNoCase("https://", landingPageUrl))>
  <cfset arrayAppend(errors, "Landing page URL must be a safe site-relative path.")>
</cfif>

<cftry>
  <cfset productService = new app.services.ProductService(config = application.app.config)>
  <cfif arrayLen(errors) EQ 0 AND productService.slugExists(slug, productId)>
    <cfset arrayAppend(errors, "Slug is already in use.")>
  </cfif>

  <cfif arrayLen(errors)>
    <cfheader statuscode="400" statustext="Bad Request">
    <cfoutput>
      <h1>Product could not be saved</h1>
      <ul>
        <cfloop array="#errors#" index="error">
          <li>#encodeForHTML(error)#</li>
        </cfloop>
      </ul>
      <p><a href="/admin/products.cfm">Back to products</a></p>
    </cfoutput>
    <cfabort>
  </cfif>

  <cfset savedId = productService.saveAdminProduct({
    productId = productId,
    name = name,
    slug = slug,
    description = description,
    priceCents = priceCents,
    currency = currency,
    stripePriceId = stripePriceId,
    productType = productType,
    isActive = isActive,
    imagePath = imagePath,
    downloadFilePath = downloadFilePath,
    landingPageUrl = landingPageUrl,
    updatedBy = "admin"
  })>

  <cflocation url="/admin/product-edit.cfm?id=#savedId#" addtoken="false">
  <cfcatch>
    <cfheader statuscode="500" statustext="Save Error">
    <cfoutput>Product could not be saved.</cfoutput>
    <cfabort>
  </cfcatch>
</cftry>
