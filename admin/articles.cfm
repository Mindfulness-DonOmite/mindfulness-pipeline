<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfinclude template="../includes/admin-guard.cfm">

<cftry>
  <cfset articleService = new app.services.ArticleService(config = application.app.config)>
  <cfset articles = articleService.listAdmin()>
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
  <title>Admin Articles</title>
  <style>
    body { font-family: Arial, sans-serif; margin: 2rem; background: #f7f7f7; color: #222; }
    table { width: 100%; border-collapse: collapse; background: #fff; }
    th, td { border-bottom: 1px solid #ddd; padding: .75rem; text-align: left; vertical-align: top; }
    th { background: #eee; }
    .actions { margin: 1rem 0; }
    .status { text-transform: capitalize; }
  </style>
</head>
<body>
  <cfoutput>
    <h1>Articles</h1>
    <p class="actions"><a href="/admin/index.cfm">Dashboard</a> | <a href="/admin/products.cfm">Products</a> | <a href="/admin/reset-items.cfm">Reset Items</a> | <a href="/admin/article-edit.cfm">New Article</a> | <a href="/">View Site</a> | <a href="/admin/logout.cfm">Log Out</a></p>
  </cfoutput>

  <cfif articles.recordCount EQ 0>
    <p>No articles found.</p>
  <cfelse>
    <table>
      <thead>
        <tr>
          <th>Title</th>
          <th>Slug</th>
          <th>Status</th>
          <th>Published</th>
          <th>Updated</th>
          <th>Action</th>
        </tr>
      </thead>
      <tbody>
        <cfoutput query="articles">
          <tr>
            <td>#encodeForHTML(Title)#</td>
            <td>#encodeForHTML(Slug)#</td>
            <td class="status">#encodeForHTML(Status)#</td>
            <td><cfif isDate(PublishedAt)>#dateFormat(PublishedAt, "yyyy-mm-dd")# #timeFormat(PublishedAt, "HH:mm")#<cfelse>-</cfif></td>
            <td><cfif isDate(UpdatedAt)>#dateFormat(UpdatedAt, "yyyy-mm-dd")# #timeFormat(UpdatedAt, "HH:mm")#<cfelse>-</cfif></td>
            <td><a href="/admin/article-edit.cfm?id=#ArticleID#">Edit</a></td>
          </tr>
        </cfoutput>
      </tbody>
    </table>
  </cfif>
</body>
</html>
