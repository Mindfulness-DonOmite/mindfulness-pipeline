<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfinclude template="../includes/admin-guard.cfm">

<cftry>
  <cfset resetItemService = new app.services.ResetItemService(config = application.app.config)>
  <cfset resetItems = resetItemService.listAdmin()>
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
  <title>Admin Reset Items</title>
  <style>
    body { font-family: Arial, sans-serif; margin: 2rem; background: #f7f7f7; color: #222; }
    table { width: 100%; border-collapse: collapse; background: #fff; }
    th, td { border-bottom: 1px solid #ddd; padding: .75rem; text-align: left; vertical-align: top; }
    th { background: #eee; }
    .actions { margin: 1rem 0; }
    .muted { color: #666; }
  </style>
</head>
<body>
  <h1>Reset Items</h1>
  <p class="actions"><a href="/admin/index.cfm">Dashboard</a> | <a href="/admin/articles.cfm">Articles</a> | <a href="/admin/products.cfm">Products</a> | <a href="/admin/reset-item-edit.cfm">New Reset Item</a> | <a href="/">View Site</a> | <a href="/admin/logout.cfm">Log Out</a></p>

  <cfif resetItems.recordCount EQ 0>
    <p>No reset items found.</p>
  <cfelse>
    <table>
      <thead>
        <tr>
          <th>Title</th>
          <th>Slug</th>
          <th>Category</th>
          <th>Duration</th>
          <th>Sort Order</th>
          <th>Active</th>
          <th>Action</th>
        </tr>
      </thead>
      <tbody>
        <cfoutput query="resetItems">
          <tr>
            <td>#encodeForHTML(Title)#</td>
            <td>#encodeForHTML(Slug)#</td>
            <td><cfif len(trim(Category ?: ""))>#encodeForHTML(Category)#<cfelse><span class="muted">-</span></cfif></td>
            <td><cfif len(trim(Duration ?: ""))>#encodeForHTML(Duration)#<cfelse><span class="muted">-</span></cfif></td>
            <td>#encodeForHTML(SortOrder)#</td>
            <td>#IsActive ? "Yes" : "No"#</td>
            <td><a href="/admin/reset-item-edit.cfm?id=#ResetItemID#">Edit</a></td>
          </tr>
        </cfoutput>
      </tbody>
    </table>
  </cfif>
</body>
</html>
