<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfsetting showdebugoutput="false">

<cftry>
  <cfset articleService = new app.services.ArticleService(config = application.app.config)>
  <cfset articles = articleService.listPublished()>
  <cfcatch>
    <cfheader statuscode="500" statustext="Configuration Error">
    <cfoutput>Article system is not configured.</cfoutput>
    <cfabort>
  </cfcatch>
</cftry>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Articles | MindfulnessPTSD.com</title>
  <meta name="description" content="Articles and resources from MindfulnessPTSD.com.">
  <link rel="canonical" href="<cfoutput>#encodeForHTMLAttribute((application.app.config.siteUrl ?: "http://localhost") & "/articles.cfm")#</cfoutput>">
  <link rel="stylesheet" href="/assets/css/site.css?v=20260330a">
  <link rel="stylesheet" href="/assets/css/index-home.css?v=20260330a">
</head>
<body class="home-page">
<cfinclude template="includes/analytics.cfm">
<cfinclude template="includes/header.cfm">

<main>
  <section class="section">
    <div class="container">
      <h1>Articles</h1>

      <cfif articles.recordCount EQ 0>
        <p>No articles have been published yet.</p>
      <cfelse>
        <cfoutput query="articles">
          <article>
            <h2><a href="/article.cfm?slug=#encodeForURL(Slug)#">#encodeForHTML(Title)#</a></h2>
            <cfif len(trim(Summary ?: ""))>
              <p>#encodeForHTML(Summary)#</p>
            </cfif>
            <cfif isDate(PublishedAt)>
              <p><small>Published #dateFormat(PublishedAt, "mmmm d, yyyy")#</small></p>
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
