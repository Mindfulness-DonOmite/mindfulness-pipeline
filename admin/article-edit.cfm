<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfinclude template="../includes/admin-guard.cfm">

<cfparam name="url.id" default="">
<cfset requestedArticleId = trim(url.id)>
<cfset articleId = len(requestedArticleId) ? val(requestedArticleId) : 0>

<cfif len(requestedArticleId) AND (!isNumeric(requestedArticleId) OR articleId LTE 0 OR articleId NEQ int(articleId))>
  <cfheader statuscode="400" statustext="Bad Request">
  <cfoutput>Invalid article ID.</cfoutput>
  <cfabort>
</cfif>

<cfset article = { ArticleID = 0, Title = "", Slug = "", SeoTitle = "", MetaDescription = "", CanonicalUrl = "", Summary = "", Body = "", Status = "draft" }>

<cftry>
  <cfset articleService = new app.services.ArticleService(config = application.app.config)>
  <cfif articleId GT 0>
    <cfset qArticle = articleService.getById(articleId)>
    <cfif qArticle.recordCount EQ 0>
      <cfheader statuscode="404" statustext="Not Found">
      <cfoutput>Article not found.</cfoutput>
      <cfabort>
    </cfif>
    <cfset article = {
      ArticleID = qArticle.ArticleID[1],
      Title = qArticle.Title[1],
      Slug = qArticle.Slug[1],
      SeoTitle = qArticle.SeoTitle[1],
      MetaDescription = qArticle.MetaDescription[1],
      CanonicalUrl = qArticle.CanonicalUrl[1],
      Summary = qArticle.Summary[1],
      Body = qArticle.Body[1],
      Status = qArticle.Status[1]
    }>
  </cfif>
  <cfcatch>
    <cfheader statuscode="500" statustext="Configuration Error">
    <cfoutput>Article admin is not configured.</cfoutput>
    <cfabort>
  </cfcatch>
</cftry>

<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <title><cfoutput>#articleId GT 0 ? "Edit Article" : "New Article"#</cfoutput></title>
  <style>
    body { font-family: Arial, sans-serif; margin: 2rem; background: #f7f7f7; color: #222; }
    label { display: block; font-weight: bold; margin-top: 1rem; }
    input, select, textarea { box-sizing: border-box; width: 100%; max-width: 900px; padding: .6rem; }
    textarea { min-height: 320px; font-family: Consolas, monospace; }
    .actions { margin-top: 1.5rem; }
  </style>
</head>
<body>
  <cfoutput>
    <p><a href="/admin/articles.cfm">Back to articles</a> | <a href="/">View Site</a> | <a href="/admin/logout.cfm">Log Out</a></p>
    <h1>#articleId GT 0 ? "Edit Article" : "New Article"#</h1>

    <form method="post" action="/admin/article-save.cfm">
      <input type="hidden" name="csrfToken" value="#encodeForHTMLAttribute(session.articleAdminCsrfToken)#">
      <input type="hidden" name="articleId" value="#encodeForHTMLAttribute(article.ArticleID)#">

      <label for="title">Title</label>
      <input id="title" name="title" maxlength="255" required value="#encodeForHTMLAttribute(article.Title)#">

      <label for="slug">Slug</label>
      <input id="slug" name="slug" maxlength="180" required pattern="[a-z0-9]+(-[a-z0-9]+)*" value="#encodeForHTMLAttribute(article.Slug)#">

      <label for="status">Status</label>
      <select id="status" name="status">
        <option value="draft" #article.Status EQ "draft" ? "selected" : ""#>Draft</option>
        <option value="published" #article.Status EQ "published" ? "selected" : ""#>Published</option>
      </select>

      <label for="seoTitle">SEO Title</label>
      <input id="seoTitle" name="seoTitle" maxlength="255" value="#encodeForHTMLAttribute(article.SeoTitle)#">

      <label for="metaDescription">Meta Description</label>
      <input id="metaDescription" name="metaDescription" maxlength="320" value="#encodeForHTMLAttribute(article.MetaDescription)#">

      <label for="canonicalUrl">Canonical URL</label>
      <input id="canonicalUrl" name="canonicalUrl" maxlength="500" value="#encodeForHTMLAttribute(article.CanonicalUrl)#">

      <label for="summary">Summary</label>
      <textarea id="summary" name="summary" maxlength="1000">#encodeForHTML(article.Summary)#</textarea>

      <label for="body">Body</label>
      <textarea id="body" name="body" required>#encodeForHTML(article.Body)#</textarea>

      <div class="actions">
        <button type="submit">Save Article</button>
      </div>
    </form>
  </cfoutput>
</body>
</html>
