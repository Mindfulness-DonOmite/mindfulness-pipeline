<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfsetting showdebugoutput="false">

<cfparam name="url.slug" default="">
<cfset slug = lCase(trim(url.slug))>

<cfif !reFind("^[a-z0-9]+(?:-[a-z0-9]+)*$", slug) OR len(slug) GT 180>
  <cfheader statuscode="400" statustext="Bad Request">
  <cfoutput>Invalid reset item slug.</cfoutput>
  <cfabort>
</cfif>

<cftry>
  <cfset resetItemService = new app.services.ResetItemService(config = application.app.config)>
  <cfset resetItem = resetItemService.getActiveBySlug(slug)>
  <cfcatch>
    <cfheader statuscode="500" statustext="Configuration Error">
    <cfoutput>Reset list is not configured.</cfoutput>
    <cfabort>
  </cfcatch>
</cftry>

<cfif resetItem.recordCount EQ 0>
  <cfheader statuscode="404" statustext="Not Found">
  <cfoutput>Reset item not found.</cfoutput>
  <cfabort>
</cfif>

<cfset siteUrl = application.app.config.siteUrl ?: "http://localhost">
<cfset canonicalUrl = siteUrl & "/reset-item.cfm?slug=" & resetItem.Slug[1]>
<cfset pageDescription = trim(resetItem.ShortDescription[1] ?: "")>
<cfset encodedBody = encodeForHTML(resetItem.Body[1])>
<cfset normalizedBody = replace(replace(encodedBody, chr(13) & chr(10), chr(10), "all"), chr(13), chr(10), "all")>
<cfset renderedBody = len(trim(normalizedBody)) ? "<p>" & reReplace(reReplace(trim(normalizedBody), chr(10) & "{2,}", "</p><p>", "all"), chr(10), "<br>", "all") & "</p>" : "">

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><cfoutput>#encodeForHTML(resetItem.Title[1])#</cfoutput> | MindfulnessPTSD.com</title>
  <cfif len(pageDescription)>
    <meta name="description" content="<cfoutput>#encodeForHTMLAttribute(pageDescription)#</cfoutput>">
  </cfif>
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
        <h1>#encodeForHTML(resetItem.Title[1])#</h1>

        <cfif len(trim(resetItem.Duration[1] ?: "")) OR len(trim(resetItem.Category[1] ?: ""))>
          <p><small><cfif len(trim(resetItem.Duration[1] ?: ""))>#encodeForHTML(resetItem.Duration[1])#</cfif><cfif len(trim(resetItem.Duration[1] ?: "")) AND len(trim(resetItem.Category[1] ?: ""))> &middot; </cfif><cfif len(trim(resetItem.Category[1] ?: ""))>#encodeForHTML(resetItem.Category[1])#</cfif></small></p>
        </cfif>

        <cfif len(trim(resetItem.ShortDescription[1] ?: ""))>
          <p><strong>#encodeForHTML(resetItem.ShortDescription[1])#</strong></p>
        </cfif>

        #renderedBody#
      </cfoutput>
    </div>
  </article>
</main>

<cfinclude template="includes/footer.cfm">
</body>
</html>
