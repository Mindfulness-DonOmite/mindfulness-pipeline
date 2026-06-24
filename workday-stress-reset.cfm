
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
<cfinclude template="includes/analytics.cfm">
<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfsetting showdebugoutput="false">
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Workday Stress Reset | MindfulnessPTSD.com</title>
  <meta name="description" content="A practical reset for work pressure, deadlines, difficult conversations, and nervous system overload during the workday.">

  <link rel="stylesheet" href="/assets/css/site.css?v=20260407a">
  <link rel="stylesheet" href="/assets/css/index-home.css?v=20260407a">
</head>
<body class="home-page">

<header class="site-header">
  <div class="container header-inner">
    <a class="brand" href="/index.cfm">MindfulnessPTSD.com</a>
    <nav class="nav" aria-label="Primary">
      <a href="/index.cfm">Home</a>
      <a href="/3-minute-reset.cfm">3-Minute Reset</a>
      <a href="/free-resources.cfm">Free Resources</a>
      <a href="/workplace-trauma-book.cfm">The Book</a>
      <a href="/contact.cfm">Contact</a>
    </nav>
  </div>
</header>

<main>
  <section class="hero">
    <div class="container">
      <div class="callout text-center">
        <span class="eyebrow">Workplace Tool</span>
        <h1>Workday Stress Reset</h1>
        <p class="subhead">
          A simple reset for work pressure, overload, difficult conversations, and nervous system stress in the middle of the day.
        </p>
        <p>
          This is not about becoming perfectly calm at work. It is about regaining enough steadiness to function, respond, and keep going.
        </p>
      </div>
    </div>
  </section>

  <section class="section-tight">
    <div class="container">
      <div class="callout">
        <span class="eyebrow">Use this when</span>
        <h2>Your workday starts running your nervous system instead of the other way around.</h2>
        <p>
          Use this reset when stress is rising fast, your focus is falling apart, or your body feels like it is still bracing for impact.
        </p>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="section-head">
        <span class="eyebrow">Step 1</span>
        <h2>Pause the spiral</h2>
        <p>
          Before you try to solve anything, interrupt the momentum.
        </p>
      </div>

      <div class="grid-2">
        <article class="card">
          <h3>Stop for 30 seconds</h3>
          <p>
            Pause typing, talking, or reacting for just a moment. Even a short interruption can help stop the stress pile-on.
          </p>
        </article>

        <article class="card">
          <h3>Unclench something</h3>
          <p>
            Drop your shoulders, loosen your jaw, or relax your hands. You are not trying to melt into a puddle — just soften one point of tension.
          </p>
        </article>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="section-head">
        <span class="eyebrow">Step 2</span>
        <h2>Get back into the room</h2>
        <p>
          Work stress can narrow your focus until everything feels urgent, hostile, or impossible. Re-orient to the actual moment.
        </p>
      </div>

      <div class="grid-4">
        <article class="card">
          <h3>Look up</h3>
          <p>Lift your eyes away from the screen and look around the room.</p>
        </article>

        <article class="card">
          <h3>Name 3 things</h3>
          <p>Name three things you can see right now.</p>
        </article>

        <article class="card">
          <h3>Feel contact</h3>
          <p>Notice your feet on the floor or your body in the chair.</p>
        </article>

        <article class="card">
          <h3>Remind yourself</h3>
          <p>
            Say quietly: <strong>“I am here. I am at work. I only need the next step.”</strong>
          </p>
        </article>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="section-head">
        <span class="eyebrow">Step 3</span>
        <h2>Reduce the load</h2>
        <p>
          Overload gets worse when everything stays equally loud. Turn something down.
        </p>
      </div>

      <div class="grid-2">
        <article class="card">
          <h3>Ways to reduce the load</h3>
          <ul class="simple-list">
            <li>Close one extra tab or window</li>
            <li>Mute a noisy notification</li>
            <li>Step away from the screen for one minute</li>
            <li>Put one task on hold instead of juggling five</li>
            <li>Lower sound, brightness, or stimulation if you can</li>
          </ul>
        </article>

        <article class="card">
          <h3>Why this matters</h3>
          <p>
            A stressed system often treats every incoming demand like an emergency. Reducing even one source of input can help your brain stop escalating.
          </p>
        </article>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="section-head">
        <span class="eyebrow">Step 4</span>
        <h2>Choose one useful next move</h2>
        <p>
          Do not try to recover the whole day at once. Pick one action that moves you forward without adding more chaos.
        </p>
      </div>

      <div class="grid-2">
        <article class="card">
          <h3>Examples</h3>
          <ul class="simple-list">
            <li>Reply to one email only</li>
            <li>Write down the real issue in one sentence</li>
            <li>Ask for a moment before responding</li>
            <li>Take a short walk to reset your body</li>
            <li>Choose the next task, not the whole list</li>
          </ul>
        </article>

        <article class="card">
          <h3>The point</h3>
          <p>
            Work stress tries to convince you that everything must be handled immediately. Often the best reset is one clear, manageable next step.
          </p>
        </article>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="callout">
        <span class="eyebrow">Common work triggers</span>
        <h2>Good times to use this reset</h2>

        <div class="grid-4">
          <article class="card">
            <h3>Before a meeting</h3>
            <p>Use it before walking into pressure or conflict.</p>
          </article>

          <article class="card">
            <h3>After a difficult interaction</h3>
            <p>Use it when your body stays activated after the conversation ends.</p>
          </article>

          <article class="card">
            <h3>When email overload hits</h3>
            <p>Use it before reacting to the whole inbox at once.</p>
          </article>

          <article class="card">
            <h3>When your focus collapses</h3>
            <p>Use it when stress makes everything blur together.</p>
          </article>
        </div>
      </div>
    </div>
  </section>

  <section class="section-tight">
    <div class="container">
      <div class="callout text-center">
        <span class="eyebrow">Build your toolkit</span>
        <h2>You do not need one perfect method.</h2>
        <p>
          Different moments call for different tools. Keep a few simple resets available so you can use what fits the situation.
        </p>

        <div class="hero-actions" style="justify-content:center;">
          <a class="btn btn-primary" href="/3-minute-reset.cfm">Try the 3-Minute Reset</a>
          <a class="btn btn-secondary" href="/quick-calm-breathing.cfm">Use Quick Calm Breathing</a>
          <a class="btn btn-soft" href="/free-resources.cfm">More Free Resources</a>
        </div>
      </div>
    </div>
  </section>
</main>

<footer class="footer">
  <div class="container">
    <div class="footer-links">
      <a href="/index.cfm">Home</a>
      <a href="/3-minute-reset.cfm">3-Minute Reset</a>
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