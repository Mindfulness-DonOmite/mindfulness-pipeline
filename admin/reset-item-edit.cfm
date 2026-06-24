<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfinclude template="../includes/admin-guard.cfm">

<cfparam name="url.id" default="">
<cfset requestedResetItemId = trim(url.id)>
<cfset resetItemId = len(requestedResetItemId) ? val(requestedResetItemId) : 0>

<cfif len(requestedResetItemId) AND (!isNumeric(requestedResetItemId) OR resetItemId LTE 0 OR resetItemId NEQ int(resetItemId))>
  <cfheader statuscode="400" statustext="Bad Request">
  <cfoutput>Invalid reset item ID.</cfoutput>
  <cfabort>
</cfif>

<cfset resetItem = { ResetItemID = 0, Title = "", Slug = "", ShortDescription = "", Body = "", Duration = "", Category = "", SortOrder = 100, IsActive = 0 }>

<cftry>
  <cfset resetItemService = new app.services.ResetItemService(config = application.app.config)>
  <cfif resetItemId GT 0>
    <cfset qResetItem = resetItemService.getById(resetItemId)>
    <cfif qResetItem.recordCount EQ 0>
      <cfheader statuscode="404" statustext="Not Found">
      <cfoutput>Reset item not found.</cfoutput>
      <cfabort>
    </cfif>
    <cfset resetItem = {
      ResetItemID = qResetItem.ResetItemID[1],
      Title = qResetItem.Title[1],
      Slug = qResetItem.Slug[1],
      ShortDescription = qResetItem.ShortDescription[1],
      Body = qResetItem.Body[1],
      Duration = qResetItem.Duration[1],
      Category = qResetItem.Category[1],
      SortOrder = qResetItem.SortOrder[1],
      IsActive = qResetItem.IsActive[1]
    }>
  </cfif>
  <cfcatch>
    <cfheader statuscode="500" statustext="Configuration Error">
    <cfoutput>Reset item admin is not configured.</cfoutput>
    <cfabort>
  </cfcatch>
</cftry>

<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <title><cfoutput>#resetItemId GT 0 ? "Edit Reset Item" : "New Reset Item"#</cfoutput></title>
  <style>
    body { font-family: Arial, sans-serif; margin: 2rem; background: #f7f7f7; color: #222; }
    label { display: block; font-weight: bold; margin-top: 1rem; }
    input, textarea { box-sizing: border-box; width: 100%; max-width: 900px; padding: .6rem; }
    textarea { min-height: 220px; font-family: Consolas, monospace; }
    .checkbox { width: auto; }
    .actions { margin-top: 1.5rem; }
  </style>
</head>
<body>
  <cfoutput>
    <p><a href="/admin/index.cfm">Dashboard</a> | <a href="/admin/reset-items.cfm">Back to reset items</a> | <a href="/admin/articles.cfm">Articles</a> | <a href="/admin/products.cfm">Products</a> | <a href="/">View Site</a> | <a href="/admin/logout.cfm">Log Out</a></p>
    <h1>#resetItemId GT 0 ? "Edit Reset Item" : "New Reset Item"#</h1>

    <form method="post" action="/admin/reset-item-save.cfm">
      <input type="hidden" name="csrfToken" value="#encodeForHTMLAttribute(session.articleAdminCsrfToken)#">
      <input type="hidden" name="resetItemId" value="#encodeForHTMLAttribute(resetItem.ResetItemID)#">

      <label for="title">Title</label>
      <input id="title" name="title" maxlength="255" required value="#encodeForHTMLAttribute(resetItem.Title)#">

      <label for="slug">Slug</label>
      <input id="slug" name="slug" maxlength="180" required pattern="[a-z0-9]+(-[a-z0-9]+)*" value="#encodeForHTMLAttribute(resetItem.Slug)#">

      <label for="shortDescription">Short Description</label>
      <textarea id="shortDescription" name="shortDescription" maxlength="500" style="min-height:90px;">#encodeForHTML(resetItem.ShortDescription)#</textarea>

      <label for="body">Body</label>
      <textarea id="body" name="body" required>#encodeForHTML(resetItem.Body)#</textarea>

      <label for="duration">Duration</label>
      <input id="duration" name="duration" maxlength="50" value="#encodeForHTMLAttribute(resetItem.Duration)#">

      <label for="category">Category</label>
      <input id="category" name="category" maxlength="120" value="#encodeForHTMLAttribute(resetItem.Category)#">

      <label for="sortOrder">Sort Order</label>
      <input id="sortOrder" name="sortOrder" type="number" min="0" step="1" required value="#encodeForHTMLAttribute(resetItem.SortOrder)#">

      <label><input class="checkbox" type="checkbox" name="isActive" value="1" #resetItem.IsActive ? "checked" : ""#> Active</label>

      <div class="actions">
        <button type="submit">Save Reset Item</button>
      </div>
    </form>
  </cfoutput>
</body>
</html>
