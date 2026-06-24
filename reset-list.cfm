<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfsetting showdebugoutput="false">

<cftry>
  <cfset resetItemService = new app.services.ResetItemService(config = application.app.config)>
  <cfset resetItems = resetItemService.listActive()>
  <cfcatch>
    <cfheader statuscode="500" statustext="Configuration Error">
    <cfoutput>Reset list is not configured.</cfoutput>
    <cfabort>
  </cfcatch>
</cftry>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Reset List | MindfulnessPTSD.com</title>
  <meta name="description" content="Short reset practices and grounding tools from MindfulnessPTSD.com.">
  <link rel="canonical" href="<cfoutput>#encodeForHTMLAttribute((application.app.config.siteUrl ?: "http://localhost") & "/reset-list.cfm")#</cfoutput>">
  <link rel="stylesheet" href="/assets/css/site.css?v=20260330a">
  <link rel="stylesheet" href="/assets/css/index-home.css?v=20260330a">
</head>
<body class="home-page">
<cfinclude template="includes/analytics.cfm">
<cfinclude template="includes/header.cfm">

<main>
  <section class="section">
    <div class="container">
      <h1>Reset List</h1>

      <cfif resetItems.recordCount EQ 0>
        <p>No reset items are available yet.</p>
      <cfelse>
        <cfoutput query="resetItems">
          <article>
            <h2><a href="/reset-item.cfm?slug=#encodeForURL(Slug)#">#encodeForHTML(Title)#</a></h2>
            <cfif len(trim(ShortDescription ?: ""))>
              <p>#encodeForHTML(ShortDescription)#</p>
            </cfif>
            <cfif len(trim(Duration ?: "")) OR len(trim(Category ?: ""))>
              <p><small><cfif len(trim(Duration ?: ""))>#encodeForHTML(Duration)#</cfif><cfif len(trim(Duration ?: "")) AND len(trim(Category ?: ""))> &middot; </cfif><cfif len(trim(Category ?: ""))>#encodeForHTML(Category)#</cfif></small></p>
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
