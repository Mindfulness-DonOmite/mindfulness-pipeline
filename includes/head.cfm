<cfparam name="pageTitle" default="MindfulnessPTSD.com">
<cfparam name="pageDescription" default="Practical mindfulness tools for stress, trauma, and daily overwhelm.">
<cfparam name="extraStyles" default="">

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><cfoutput>#encodeForHtml(pageTitle)#</cfoutput></title>
<meta name="description" content="<cfoutput>#encodeForHtmlAttribute(pageDescription)#</cfoutput>">

<link rel="icon" type="image/png" href="/assets/images/favicon.png?v=1">

<link rel="stylesheet" href="/assets/css/site.css?v=20260408b">
<link rel="stylesheet" href="/assets/css/index-home.css?v=20260408b">

<cfif len(extraStyles)>
  <cfoutput>#extraStyles#</cfoutput>
</cfif>