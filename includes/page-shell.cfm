<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfsetting showdebugoutput="false">

<cfparam name="pageTitle" default="MindfulnessPTSD.com">
<cfparam name="pageDescription" default="Practical mindfulness tools for stress, trauma, and daily overwhelm.">
<cfparam name="bodyClass" default="home-page">
<cfparam name="contentTemplate" default="">
<cfparam name="extraStyles" default="">

<!DOCTYPE html>
<html lang="en">
<head>
  <cfinclude template="head.cfm">
</head>
<body class="<cfoutput>#encodeForHtmlAttribute(bodyClass)#</cfoutput>">
  
  <cfinclude template="header.cfm">

  <main>
    <cfif len(contentTemplate)>
      <cfinclude template="#contentTemplate#">
    <cfelse>
      <section class="section">
        <div class="container">
          <div class="callout">
            <span class="eyebrow">Missing content</span>
            <h1>No content template set</h1>
            <p>This page does not yet point to a body template.</p>
          </div>
        </div>
      </section>
    </cfif>
  </main>

  <cfinclude template="footer.cfm">
  <cfinclude template="tracking.cfm">

</body>
</html>