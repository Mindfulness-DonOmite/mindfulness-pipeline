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

<cfparam name="form.articleId" default="0">
<cfparam name="form.title" default="">
<cfparam name="form.slug" default="">
<cfparam name="form.status" default="draft">
<cfparam name="form.seoTitle" default="">
<cfparam name="form.metaDescription" default="">
<cfparam name="form.canonicalUrl" default="">
<cfparam name="form.summary" default="">
<cfparam name="form.body" default="">

<cfset articleId = val(form.articleId)>
<cfset title = trim(form.title)>
<cfset slug = lCase(trim(form.slug))>
<cfset status = lCase(trim(form.status))>
<cfset seoTitle = trim(form.seoTitle)>
<cfset metaDescription = trim(form.metaDescription)>
<cfset canonicalUrl = trim(form.canonicalUrl)>
<cfset summary = trim(form.summary)>
<cfset body = trim(form.body)>
<cfset errors = []>

<cfif len(trim(form.articleId)) AND (!isNumeric(form.articleId) OR articleId LT 0 OR articleId NEQ int(articleId))>
  <cfset arrayAppend(errors, "ArticleID must be an integer.")>
</cfif>
<cfif NOT len(title) OR len(title) GT 255>
  <cfset arrayAppend(errors, "Title is required and must be 255 characters or fewer.")>
</cfif>
<cfif NOT len(slug) OR len(slug) GT 180 OR !reFind("^[a-z0-9]+(?:-[a-z0-9]+)*$", slug)>
  <cfset arrayAppend(errors, "Slug is required and may contain only lowercase letters, numbers, and hyphens.")>
</cfif>
<cfif NOT listFind("draft,published", status)>
  <cfset arrayAppend(errors, "Status must be draft or published.")>
</cfif>
<cfif NOT len(body)>
  <cfset arrayAppend(errors, "Body is required.")>
</cfif>
<cfif len(seoTitle) GT 255>
  <cfset arrayAppend(errors, "SEO title must be 255 characters or fewer.")>
</cfif>
<cfif len(metaDescription) GT 320>
  <cfset arrayAppend(errors, "Meta description must be 320 characters or fewer.")>
</cfif>
<cfif len(canonicalUrl) GT 500>
  <cfset arrayAppend(errors, "Canonical URL must be 500 characters or fewer.")>
</cfif>
<cfif len(summary) GT 1000>
  <cfset arrayAppend(errors, "Summary must be 1000 characters or fewer.")>
</cfif>

<cftry>
  <cfset articleService = new app.services.ArticleService(config = application.app.config)>
  <cfif arrayLen(errors) EQ 0 AND articleService.slugExists(slug, articleId)>
    <cfset arrayAppend(errors, "Slug is already in use.")>
  </cfif>

  <cfif arrayLen(errors)>
    <cfheader statuscode="400" statustext="Bad Request">
    <cfoutput>
      <h1>Article could not be saved</h1>
      <ul>
        <cfloop array="#errors#" index="error">
          <li>#encodeForHTML(error)#</li>
        </cfloop>
      </ul>
      <p><a href="/admin/articles.cfm">Back to articles</a></p>
    </cfoutput>
    <cfabort>
  </cfif>

  <cfset savedId = articleService.saveAdminArticle({
    articleId = articleId,
    title = title,
    slug = slug,
    seoTitle = seoTitle,
    metaDescription = metaDescription,
    canonicalUrl = canonicalUrl,
    summary = summary,
    body = body,
    status = status,
    updatedBy = "admin"
  })>

  <cflocation url="/admin/article-edit.cfm?id=#savedId#" addtoken="false">
  <cfcatch>
    <cfheader statuscode="500" statustext="Save Error">
    <cfoutput>Article could not be saved.</cfoutput>
    <cfabort>
  </cfcatch>
</cftry>
