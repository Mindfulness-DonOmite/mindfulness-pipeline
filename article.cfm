<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfsetting showdebugoutput="false">

<cfparam name="url.slug" default="">
<cfset slug = lCase(trim(url.slug))>

<cfif !reFind("^[a-z0-9]+(?:-[a-z0-9]+)*$", slug) OR len(slug) GT 180>
  <cfheader statuscode="400" statustext="Bad Request">
  <cfoutput>Invalid article slug.</cfoutput>
  <cfabort>
</cfif>

<cftry>
  <cfset articleService = new app.services.ArticleService(config = application.app.config)>
  <cfset article = articleService.getPublishedBySlug(slug)>
  <cfcatch>
    <cfheader statuscode="500" statustext="Configuration Error">
    <cfoutput>Article system is not configured.</cfoutput>
    <cfabort>
  </cfcatch>
</cftry>

<cfif article.recordCount EQ 0>
  <cfheader statuscode="404" statustext="Not Found">
  <cfoutput>Article not found.</cfoutput>
  <cfabort>
</cfif>

<cfset pageTitle = len(trim(article.SeoTitle[1] ?: "")) ? article.SeoTitle[1] : article.Title[1]>
<cfset pageDescription = trim(article.MetaDescription[1] ?: "")>
<cfset siteUrl = application.app.config.siteUrl ?: "http://localhost">
<cfset canonicalUrl = len(trim(article.CanonicalUrl[1] ?: "")) ? article.CanonicalUrl[1] : siteUrl & "/article.cfm?slug=" & article.Slug[1]>
<cfset encodedBody = encodeForHTML(article.Body[1])>
<cfset normalizedBody = replace(replace(encodedBody, chr(13) & chr(10), chr(10), "all"), chr(13), chr(10), "all")>
<cfset renderedBody = "<p>" & reReplace(reReplace(trim(normalizedBody), chr(10) & "{2,}", "</p><p>", "all"), chr(10), "<br>", "all") & "</p>">

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><cfoutput>#encodeForHTML(pageTitle)#</cfoutput></title>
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
      <h1><cfoutput>#encodeForHTML(article.Title[1])#</cfoutput></h1>
      <cfif isDate(article.PublishedAt[1])>
        <p><small>Published <cfoutput>#dateFormat(article.PublishedAt[1], "mmmm d, yyyy")#</cfoutput></small></p>
      </cfif>

      <cfif len(trim(article.Summary[1] ?: ""))>
        <p><strong><cfoutput>#encodeForHTML(article.Summary[1])#</cfoutput></strong></p>
      </cfif>

      <cfoutput>#renderedBody#</cfoutput>
    </div>
  </article>
</main>

<cfinclude template="includes/footer.cfm">
</body>
</html>
