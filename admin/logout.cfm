<cfprocessingdirective pageencoding="utf-8">
<cfsetting showdebugoutput="false">

<cfset session.isArticleAdmin = false>
<cfset structDelete(session, "articleAdminCsrfToken")>
<cflocation url="/admin/login.cfm" addtoken="false">
