<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfinclude template="../includes/admin-guard.cfm">

<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <title>Admin Dashboard</title>
  <style>
    body { font-family: Arial, sans-serif; margin: 2rem; background: #f7f7f7; color: #222; }
    .panel { max-width: 640px; background: #fff; padding: 1.5rem; border: 1px solid #ddd; }
    li { margin: .75rem 0; }
  </style>
</head>
<body>
  <div class="panel">
    <h1>Admin Dashboard</h1>
    <ul>
      <li><a href="/admin/articles.cfm">Article Admin</a></li>
      <li><a href="/admin/products.cfm">Product Admin</a></li>
      <li><a href="/admin/reset-items.cfm">Reset Items</a></li>
      <li><a href="/">View Site</a></li>
      <li><a href="/admin/logout.cfm">Logout</a></li>
    </ul>
  </div>
</body>
</html>
