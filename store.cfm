<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfsetting showdebugoutput="false">

<cftry>
  <cfset productService = new app.services.ProductService(config = application.app.config)>
  <cfset products = productService.listActive()>
  <cfcatch>
    <cfheader statuscode="500" statustext="Configuration Error">
    <cfoutput>Store is not configured.</cfoutput>
    <cfabort>
  </cfcatch>
</cftry>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Store | MindfulnessPTSD.com</title>
  <meta name="description" content="MindfulnessPTSD.com store products and resources.">
  <link rel="canonical" href="<cfoutput>#encodeForHTMLAttribute((application.app.config.siteUrl ?: "http://localhost") & "/store.cfm")#</cfoutput>">
  <link rel="stylesheet" href="/assets/css/site.css?v=20260330a">
  <link rel="stylesheet" href="/assets/css/index-home.css?v=20260330a">
</head>
<body class="home-page">
<cfinclude template="includes/analytics.cfm">
<cfinclude template="includes/header.cfm">

<main>
  <section class="section">
    <div class="container">
      <h1>Store</h1>

      <cfif products.recordCount EQ 0>
        <p>No products are available yet.</p>
      <cfelse>
        <cfoutput query="products">
          <cfset productUrl = "/product.cfm?slug=" & encodeForURL(Slug)>
          <cfset landingPageUrl = trim(LandingPageUrl ?: "")>
          <cfif len(landingPageUrl) AND left(landingPageUrl, 1) EQ "/" AND left(landingPageUrl, 2) NEQ "//" AND NOT find("\", landingPageUrl) AND NOT findNoCase("javascript:", landingPageUrl) AND NOT findNoCase("http://", landingPageUrl) AND NOT findNoCase("https://", landingPageUrl)>
            <cfset productUrl = landingPageUrl>
          </cfif>
          <article>
            <cfif len(trim(ImagePath ?: ""))>
              <p><img src="#encodeForHTMLAttribute(ImagePath)#" alt="#encodeForHTMLAttribute(Name)#" style="max-width:180px;height:auto;"></p>
            </cfif>
            <h2><a href="#encodeForHTMLAttribute(productUrl)#">#encodeForHTML(Name)#</a></h2>
            <p><strong>#encodeForHTML(productService.formatPrice(PriceCents, Currency))#</strong></p>
            <cfif len(trim(Description ?: ""))>
              <p>#encodeForHTML(Description)#</p>
            </cfif>
          </article>
        </cfoutput>
      </cfif>
    </div>
  </section>
</main>

<cfinclude template="includes/footer.cfm">
</body>
</html>
