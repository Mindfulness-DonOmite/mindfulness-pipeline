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

<cfparam name="form.resetItemId" default="0">
<cfparam name="form.title" default="">
<cfparam name="form.slug" default="">
<cfparam name="form.shortDescription" default="">
<cfparam name="form.body" default="">
<cfparam name="form.duration" default="">
<cfparam name="form.category" default="">
<cfparam name="form.sortOrder" default="">
<cfparam name="form.isActive" default="0">

<cfset resetItemId = val(form.resetItemId)>
<cfset title = trim(form.title)>
<cfset slug = lCase(trim(form.slug))>
<cfset shortDescription = trim(form.shortDescription)>
<cfset body = trim(form.body)>
<cfset duration = trim(form.duration)>
<cfset category = trim(form.category)>
<cfset sortOrder = val(form.sortOrder)>
<cfset isActive = (structKeyExists(form, "isActive") AND form.isActive EQ "1") ? 1 : 0>
<cfset errors = []>

<cfif len(trim(form.resetItemId)) AND (!isNumeric(form.resetItemId) OR resetItemId LT 0 OR resetItemId NEQ int(resetItemId))>
  <cfset arrayAppend(errors, "ResetItemID must be an integer.")>
</cfif>
<cfif NOT len(title) OR len(title) GT 255>
  <cfset arrayAppend(errors, "Title is required and must be 255 characters or fewer.")>
</cfif>
<cfif NOT len(slug) OR len(slug) GT 180 OR !reFind("^[a-z0-9]+(?:-[a-z0-9]+)*$", slug)>
  <cfset arrayAppend(errors, "Slug is required and may contain only lowercase letters, numbers, and hyphens.")>
</cfif>
<cfif len(shortDescription) GT 500>
  <cfset arrayAppend(errors, "Short description must be 500 characters or fewer.")>
</cfif>
<cfif NOT len(body)>
  <cfset arrayAppend(errors, "Body is required.")>
</cfif>
<cfif len(duration) GT 50>
  <cfset arrayAppend(errors, "Duration must be 50 characters or fewer.")>
</cfif>
<cfif len(category) GT 120>
  <cfset arrayAppend(errors, "Category must be 120 characters or fewer.")>
</cfif>
<cfif NOT len(trim(form.sortOrder)) OR !isNumeric(form.sortOrder) OR sortOrder LT 0 OR sortOrder NEQ int(sortOrder)>
  <cfset arrayAppend(errors, "SortOrder is required and must be an integer greater than or equal to 0.")>
</cfif>

<cftry>
  <cfset resetItemService = new app.services.ResetItemService(config = application.app.config)>
  <cfif arrayLen(errors) EQ 0 AND resetItemService.slugExists(slug, resetItemId)>
    <cfset arrayAppend(errors, "Slug is already in use.")>
  </cfif>

  <cfif arrayLen(errors)>
    <cfheader statuscode="400" statustext="Bad Request">
    <cfoutput>
      <h1>Reset item could not be saved</h1>
      <ul>
        <cfloop array="#errors#" index="error">
          <li>#encodeForHTML(error)#</li>
        </cfloop>
      </ul>
      <p><a href="/admin/reset-items.cfm">Back to reset items</a></p>
    </cfoutput>
    <cfabort>
  </cfif>

  <cfset savedId = resetItemService.saveAdminResetItem({
    resetItemId = resetItemId,
    title = title,
    slug = slug,
    shortDescription = shortDescription,
    body = body,
    duration = duration,
    category = category,
    sortOrder = sortOrder,
    isActive = isActive,
    updatedBy = "admin"
  })>

  <cflocation url="/admin/reset-item-edit.cfm?id=#savedId#" addtoken="false">
  <cfcatch>
    <cfheader statuscode="500" statustext="Save Error">
    <cfoutput>Reset item could not be saved.</cfoutput>
    <cfabort>
  </cfcatch>
</cftry>
