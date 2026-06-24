<cfsilent>
  <cfset analyticsConfig = {}>
  <cfif structKeyExists(application, "app") AND structKeyExists(application.app, "config") AND structKeyExists(application.app.config, "analytics")>
    <cfset analyticsConfig = application.app.config.analytics>
  </cfif>

  <cfset googleMeasurementId = structKeyExists(analyticsConfig, "googleMeasurementId") ? reReplace(trim(analyticsConfig.googleMeasurementId), "[^A-Za-z0-9_-]", "", "all") : "">
  <cfset metaPixelId = structKeyExists(analyticsConfig, "metaPixelId") ? reReplace(trim(analyticsConfig.metaPixelId), "[^A-Za-z0-9_-]", "", "all") : "">
  <cfset shouldRenderAnalytics = structKeyExists(request, "analyticsEnabled") AND request.analyticsEnabled>
</cfsilent>

<cfif shouldRenderAnalytics>
  <cfif len(metaPixelId)>
    <!-- Meta Pixel Code -->
    <script>
      !function(f,b,e,v,n,t,s)
      {if(f.fbq)return;n=f.fbq=function(){n.callMethod?
      n.callMethod.apply(n,arguments):n.queue.push(arguments)};
      if(!f._fbq)f._fbq=n;n.push=n;n.loaded=!0;n.version='2.0';
      n.queue=[];t=b.createElement(e);t.async=!0;
      t.src=v;s=b.getElementsByTagName(e)[0];
      s.parentNode.insertBefore(t,s)}(window, document,'script',
      'https://connect.facebook.net/en_US/fbevents.js');
      fbq('init', '<cfoutput>#metaPixelId#</cfoutput>');
      fbq('track', 'PageView');
    </script>
    <noscript>
      <img height="1" width="1" style="display:none"
           src="https://www.facebook.com/tr?id=<cfoutput>#metaPixelId#</cfoutput>&ev=PageView&noscript=1" />
    </noscript>
    <!-- End Meta Pixel Code -->
  </cfif>

  <cfif len(googleMeasurementId)>
    <!-- Google tag (gtag.js) -->
    <script async src="https://www.googletagmanager.com/gtag/js?id=<cfoutput>#googleMeasurementId#</cfoutput>"></script>
    <script>
      window.dataLayer = window.dataLayer || [];
      function gtag(){dataLayer.push(arguments);}
      gtag('js', new Date());
      gtag('config', '<cfoutput>#googleMeasurementId#</cfoutput>', {
        page_path: window.location.pathname + window.location.search
      });
    </script>
  </cfif>
</cfif>
