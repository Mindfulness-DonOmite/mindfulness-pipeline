<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfsetting showdebugoutput="false">
<!--- Personal Traffic logger --->
<cfset visitorIP = trim(cgi.remote_addr)>
<cfset userAgent = lcase(trim(cgi.http_user_agent))>
<cfset scriptName = cgi.script_name>
<cfset referrer = "">
<cfset queryString = "">

<cfif structKeyExists(cgi, "http_referer")>
    <cfset referrer = replace(cgi.http_referer, ",", ";", "all")>
</cfif>

<cfif structKeyExists(cgi, "query_string")>
    <cfset queryString = replace(cgi.query_string, ",", ";", "all")>
</cfif>

<!--- Your IP(s) to exclude --->
<cfset blockedIPs = "172.59.172.164">

<!--- Detect blocked IP --->
<cfset isBlockedIP = listFindNoCase(blockedIPs, visitorIP) GT 0>

<!--- Detect obvious bots / crawlers / ad preview fetchers --->
<cfset isBot = (
    findNoCase("facebookexternalhit", userAgent) OR
    findNoCase("meta-externalads", userAgent) OR
    findNoCase("googlebot", userAgent) OR
    findNoCase("bingpreview", userAgent) OR
    findNoCase("headless", userAgent) OR
    findNoCase("crawler", userAgent) OR
    findNoCase("bot", userAgent) OR
    findNoCase("spider", userAgent) OR
    findNoCase("preview", userAgent)
)>

<!--- Only log if not your IP and not an obvious bot --->
<cfif structKeyExists(request, "csvLoggingEnabled") AND request.csvLoggingEnabled AND NOT isBlockedIP AND NOT isBot>
	<cfif cgi.remote_addr EQ "172.59.172.164">
    	<cfabort>
	</cfif>
    <cfset logPath = request.visitLogPath>
    <cfset logLine = dateFormat(now(),"yyyy-mm-dd") & "," &
        timeFormat(now(),"HH:mm:ss") & "," &
        scriptName & "," &
        visitorIP & "," &
        replace(cgi.http_user_agent, ",", ";", "all") & "," &
        referrer & "," &
        queryString & chr(13) & chr(10)>

    <cflock timeout="5" scope="application" type="exclusive">
        <cffile action="append" file="#logPath#" output="#logLine#">
    </cflock>

</cfif>
<!--- end logger --->
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>3-Minute Reset | MindfulnessPTSD.com</title>
  <meta name="description" content="A simple 3-minute reset for stress, PTSD, workplace overload, and nervous system overwhelm.">

  <link rel="stylesheet" href="/assets/css/site.css?v=20260330a">
  <link rel="stylesheet" href="/assets/css/index-home.css?v=20260330a">
</head>
<body class="home-page">
<cfinclude template="includes/analytics.cfm">
<header class="site-header">
  <div class="container header-inner">
    <a class="brand" href="/index.cfm">MindfulnessPTSD.com</a>
    <nav class="nav" aria-label="Primary">
      <a href="/index.cfm">Home</a>
      <a href="/free-resources.cfm">Free Resources</a>
      <a href="/workplace-trauma-book.cfm">The Book</a>
    </nav>
  </div>
</header>

<main>
  <section class="hero">
    <div class="container">
      <div class="callout text-center">
        <span class="eyebrow">Quick support for overloaded moments</span>
        <h1>The 3-Minute Reset</h1>
        <p class="subhead">
          A simple reset for moments when your mind is racing, your body is tense,
          or your stress level suddenly spikes.
        </p>
        <p>
          This is not about doing it perfectly. It is about interrupting the spiral
          and helping your system settle just enough to think clearly again.
        </p>
      </div>
    </div>
  </section>

  <section class="section-tight">
    <div class="container">
      <div class="callout">
        <span class="eyebrow">Before you begin</span>
        <h2>If you are overwhelmed right now, do not overthink this.</h2>
        <p>
          You do not need a perfect posture, a quiet room, or a blank mind.
          Just follow the steps below and do the best you can with the moment you are in.
        </p>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="section-head">
        <span class="eyebrow">Minute 1</span>
        <h2>Slow the body down first.</h2>
        <p>
          When stress spikes, your body often reacts before your thoughts catch up.
          Start here.
        </p>
      </div>

      <div class="grid-2">
        <article class="card">
          <h3>Step 1: Plant your feet</h3>
          <p>
            Put both feet on the floor if you can. Press down slightly.
            Feel the contact between your body and the ground.
          </p>
        </article>

        <article class="card">
          <h3>Step 2: Drop your shoulders</h3>
          <p>
            Let your shoulders unclench just a little. Unhook your jaw if it is tight.
            You do not need to fully relax. Just soften.
          </p>
        </article>

        <article class="card">
          <h3>Step 3: Exhale longer than you inhale</h3>
          <p>
            Breathe in gently through your nose for a count of 4.  
            Breathe out slowly for a count of 6.
          </p>
          <p>
            Repeat that 3 times.
          </p>
        </article>

        <article class="card">
          <h3>What matters most</h3>
          <p>
            The goal is not “deep breathing.”  
            The goal is to signal to your system:
            <strong>I am not adding more fuel right now.</strong>
          </p>
        </article>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="section-head">
        <span class="eyebrow">Minute 2</span>
        <h2>Reconnect with what is real.</h2>
        <p>
          Stress and trauma responses can narrow your attention and pull you into spiraling,
          scanning, or shutdown. This step helps widen your awareness again.
        </p>
      </div>

      <div class="grid-4">
        <article class="card">
          <h3>Look</h3>
          <p>Name <strong>3 things</strong> you can see right now.</p>
        </article>

        <article class="card">
          <h3>Feel</h3>
          <p>Name <strong>2 things</strong> you can physically feel.</p>
        </article>

        <article class="card">
          <h3>Hear</h3>
          <p>Name <strong>2 sounds</strong> you can hear.</p>
        </article>

        <article class="card">
          <h3>Orient</h3>
          <p>
            Quietly remind yourself:
            <strong>“I am here. This is where I am. This is what is happening right now.”</strong>
          </p>
        </article>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="section-head">
        <span class="eyebrow">Minute 3</span>
        <h2>Choose one small next step.</h2>
        <p>
          Once your system settles even a little, do not try to solve everything.
          Just pick one manageable next move.
        </p>
      </div>

      <div class="grid-2">
        <article class="card">
          <h3>Examples of one next step</h3>
          <ul>
            <li>Drink some water</li>
            <li>Step outside for 2 minutes</li>
            <li>Reply to only one email</li>
            <li>Write down what is actually bothering you</li>
            <li>Stand up and move your body</li>
            <li>Take a short pause before responding</li>
          </ul>
        </article>

        <article class="card">
          <h3>The key idea</h3>
          <p>
            Stress often makes everything feel urgent and huge.
            One small next step helps your brain re-enter the present instead of staying trapped in overload.
          </p>
          <p>
            <strong>You are not trying to fix your whole life in 3 minutes.</strong><br>
            You are just trying to get your footing back.
          </p>
        </article>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="callout">
        <span class="eyebrow">Use this when...</span>
        <h2>Good times to use the 3-Minute Reset</h2>

        <div class="grid-4">
          <article class="card">
            <h3>Before a stressful meeting</h3>
          </article>
          <article class="card">
            <h3>After a triggering conversation</h3>
          </article>
          <article class="card">
            <h3>When your thoughts start spiraling</h3>
          </article>
          <article class="card">
            <h3>When your body feels “stuck on alert”</h3>
          </article>
        </div>
      </div>
    </div>
  </section>

  <section class="section-tight">
    <div class="container">
      <div class="callout text-center">
        <span class="eyebrow">Want more tools like this?</span>
        <h2>Get more free reset tools.</h2>
        <p>
          If this helped, you can grab more practical tools for stress, grounding,
          and workplace overload.
        </p>

        <div class="hero-actions" style="justify-content:center;">
          <a class="btn btn-primary" href="/free-resources.cfm">Get Free Resources</a>
          <a class="btn btn-secondary" href="/workplace-trauma-book.cfm">Explore the Book</a>
        </div>
      </div>
    </div>
  </section>
</main>

<footer class="footer">
  <div class="container">
    <div class="footer-links">
      <a href="/index.cfm">Home</a>
      <a href="/free-resources.cfm">Free Resources</a>
      <a href="/workplace-trauma-book.cfm">The Book</a>
      <a href="/privacy-policy.cfm">Privacy Policy</a>
      <a href="/contact.cfm">Contact</a>
    </div>

    <div class="small-note">
      Practical mindfulness tools for stress, trauma, and daily overwhelm.
    </div>
  </div>
</footer>

</body>
</html>