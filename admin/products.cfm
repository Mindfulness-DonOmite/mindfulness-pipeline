<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfinclude template="../includes/admin-guard.cfm">

<cftry>
  <cfset productService = new app.services.ProductService(config = application.app.config)>
  <cfset products = productService.listAdmin()>
  <cfcatch>
    <cfheader statuscode="500" statustext="Configuration Error">
    <cfoutput>Product admin is not configured.</cfoutput>
    <cfabort>
  </cfcatch>
</cftry>

<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <title>Admin Products</title>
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
  <h1>Products</h1>
  <p class="actions"><a href="/admin/index.cfm">Dashboard</a> | <a href="/admin/articles.cfm">Articles</a> | <a href="/admin/reset-items.cfm">Reset Items</a> | <a href="/admin/product-edit.cfm">New Product</a> | <a href="/">View Site</a> | <a href="/admin/logout.cfm">Log Out</a></p>

  <cfif products.recordCount EQ 0>
    <p>No products found.</p>
  <cfelse>
    <table>
      <thead>
        <tr>
          <th>Name</th>
          <th>Slug</th>
          <th>Type</th>
          <th>Price</th>
          <th>Active</th>
          <th>Landing Page</th>
          <th>Action</th>
        </tr>
      </thead>
      <tbody>
        <cfoutput query="products">
          <tr>
            <td>#encodeForHTML(Name)#</td>
            <td>#encodeForHTML(Slug)#</td>
            <td>#encodeForHTML(ProductType)#</td>
            <td>#encodeForHTML(productService.formatPrice(PriceCents, Currency))#</td>
            <td>#IsActive ? "Yes" : "No"#</td>
            <td><cfif len(trim(LandingPageUrl ?: ""))>#encodeForHTML(LandingPageUrl)#<cfelse><span class="muted">-</span></cfif></td>
            <td><a href="/admin/product-edit.cfm?id=#ProductID#">Edit</a></td>
          </tr>
        </cfoutput>
      </tbody>
    </table>
  </cfif>
</body>
</html>
