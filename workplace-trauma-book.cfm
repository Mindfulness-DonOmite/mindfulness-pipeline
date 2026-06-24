<cfprocessingdirective pageencoding="utf-8">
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
<cfinclude template="includes/analytics.cfm">
<meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Mindfulness for PTSD and Workplace Trauma</title>
  <meta name="description" content="A practical guide for veterans, trauma survivors, and professionals who need real-world tools to calm anxiety, stop stress spirals, and stay grounded at work.">
 	<link rel="stylesheet" href="/assets/css/site.css">
	<link rel="stylesheet" href="/assets/css/book.css">
</head>
<body class="book-page">
	<header class="site-header">
  <div class="container header-inner">
    <a class="brand" href="/index.cfm">MindfulnessPTSD.com</a>
    <nav class="nav" aria-label="Primary">
      <a href="/3-minute-reset.cfm">3-Minute Reset</a>
      <a href="/free-resources.cfm">Free Resources</a>
      <a href="/articles.cfm">Articles</a>
      <a href="/store.cfm">Store</a>
      <a href="/reset-list.cfm">Reset List</a>
      <a href="/workplace-trauma-book.cfm" class="active">The Book</a>
      <a href="/contact.cfm">Contact</a>
    </nav>
  </div>
</header>
	
<input type="hidden" id="analyticsSessionId" name="analyticsSessionId" value="">
<input type="hidden" id="analyticsVisitId" name="analyticsVisitId" value="">
	
  <div class="wrap">
    <section class="hero">
      <div class="hero-grid">

        <div>
          <div class="eyebrow">Instant PDF Download</div>

          <h1>PTSD Doesn’t Clock Out <br>When Work Starts</h1>

          <p class="subhead">
           You can look completely fine while your body stays in survival mode all day.
          </p>

          <p class="lead">
            A practical guide for veterans, trauma survivors, and professionals who need real tools to interrupt stress reactions and stay grounded at work.
          </p>

          <div class="highlight-box" style="margin: 22px 0;">
            
            <p class="note">
              Your brain is doing exactly what it learned to do: stay alert, stay guarded, stay ready.
              This guide shows you how to reset that response in real time, in real work situations.
            </p>
          </div>

          <div class="benefit-strip">
            <div class="pill">Use at your desk</div>
            <div class="pill">Fast, practical techniques</div>
            <div class="pill">Built for real work stress</div>
            <div class="pill">No mindfulness experience needed</div>
          </div>
			<div class="helps-box">
			  <p class="helps-kicker">Practical, real-world support</p>
			  <h3>This guide helps you:</h3>
			  <ul class="helps-list">
				<li>Interrupt stress reactions fast</li>
				<li>Get out of survival mode</li>
				<li>Stay grounded during meetings, noise, and pressure</li>
				<li>Regain focus when your system is overloaded</li>
			  </ul>
			</div>
          <div class="hero-cta-row">
            <button id="buyBtnTop" class="btn" type="button" data-checkout-button="true" data-product-slug="workplace-trauma-book">Get the Guide Now — $19.00</button>
            <a class="btn btn-secondary" href="#inside">See what’s inside</a>
          </div>

          <div class="microcopy">
            Instant PDF download • One-time purchase • Start reading in minutes
          </div>
        </div>

        <aside class="card buy-card" id="buy">
          <div class="cover-frame">
			  <img
				class="cover"
				src="/assets/images/mindfulness-ptsd-cover.jpg"
				alt="Mindfulness for PTSD and Workplace Trauma cover"
			  >
			</div>
			<div class="buy-badge">Instant Access</div>
          <div class="price">$19.00</div>
          <div class="price-note">Instant PDF access after checkout.</div>

          <button id="buyBtn" class="btn" type="button" data-checkout-button="true" data-product-slug="workplace-trauma-book">Download the PDF Now</button>
          <div id="buyMsg" class="buy-msg"></div>

          <ul class="trust-list">
            <li>Instant digital delivery</li>
            <li>Focused on workplace-triggered stress and trauma</li>
            <li>Practical techniques, not vague inspiration</li>
            <li>Useful during meetings, deadlines, conflict, and overload</li>
          </ul>
        </aside>

      </div>
    </section>

    <section class="section">
      <div class="card section-card">
        <h2>If this feels familiar, this guide was written for you.</h2>
        <div class="grid-2">
          <div class="mini-card">
            <h3>You look composed, but stay on edge</h3>
            <p>You may appear calm on the outside while dealing with racing thoughts, shutdown, dread, hypervigilance, or the constant effort of holding yourself together.</p>
          </div>

          <div class="mini-card">
            <h3>Work keeps activating your stress response</h3>
            <p>Meetings, emails, noise, pressure, conflict, and deadlines can all push your nervous system right back into survival mode.</p>
          </div>

          <div class="mini-card">
            <h3>You overthink everything after work</h3>
            <p>The workday ends, but your mind keeps replaying, scanning, and bracing. It gets exhausting.</p>
          </div>

          <div class="mini-card">
            <h3>You still need to function anyway</h3>
            <p>This guide focuses on techniques you can actually use in the middle of real life, not only under perfect conditions.</p>
          </div>
        </div>
      </div>
    </section>

    <section id="inside" class="section">
      <div class="card section-card">
        <h2>What’s inside</h2>
        <div class="grid-2">
          <div>
            <ul class="bullets">
              <li>How trauma responses can show up during ordinary workdays</li>
              <li>Simple techniques to calm anxiety and interrupt stress spirals</li>
              <li>Ways to stay grounded during meetings, deadlines, and pressure moments</li>
              <li>Practical strategies for regaining steadiness and professional confidence</li>
              <li>Tools you can use immediately, even without prior mindfulness experience</li>
            </ul>
          </div>
          <div class="highlight-box">
            <div class="quote">This is not generic mindfulness advice.</div>
            <p class="note">
              It is built for people trying to manage real triggers in real workplaces.
              The goal is not to become perfectly calm. The goal is to function better, feel steadier, and recover faster.
            </p>
          </div>
        </div>
      </div>
    </section>

    <section class="section">
      <div class="card section-card">
        <h2>What makes this different</h2>
        <div class="grid-3">
          <div class="mini-card">
            <h3>Practical, not abstract</h3>
            <p>No “just relax” advice. No vague theory. The focus is on usable techniques for real moments.</p>
          </div>

          <div class="mini-card">
            <h3>Built for work situations</h3>
            <p>These tools are meant for the pressure of actual jobs, not ideal quiet spaces that rarely exist during the day.</p>
          </div>

          <div class="mini-card">
            <h3>Fast enough to use now</h3>
            <p>You do not need an hour, a retreat, or perfect focus. You need something that helps when stress hits.</p>
          </div>
        </div>
      </div>
    </section>

    <section class="section">
      <div class="card section-card">
        <h2>Who this is for</h2>
        <div class="grid-3">
          <div class="mini-card">
            <h3>Veterans</h3>
            <p>For those carrying trauma history into civilian work, daily routines, and professional expectations.</p>
          </div>
          <div class="mini-card">
            <h3>Trauma survivors</h3>
            <p>For people whose stress response gets activated in environments that are supposed to feel normal.</p>
          </div>
          <div class="mini-card">
            <h3>Professionals under chronic stress</h3>
            <p>For people trying to stay productive, present, and steady while their nervous system is under strain.</p>
          </div>
        </div>
      </div>
    </section>

    <section class="section">
      <div class="card section-card">
        <h2>Why readers buy this guide</h2>
        <div class="grid-2">
          <div class="mini-card">
            <h3>Because it feels immediately relevant</h3>
            <p>It speaks directly to the hidden internal struggle of trying to function at work while your mind is still reacting like there is danger everywhere.</p>
          </div>
          <div class="mini-card">
            <h3>Because it respects real life</h3>
            <p>You may not have a quiet room, extra time, or ideal conditions. This guide was built with that reality in mind.</p>
          </div>
        </div>
      </div>
    </section>
<section class="section">
  <div class="card section-card affiliate-support-box">

    <h2>Optional Support for Calming the Nervous System</h2>

    <p>
      Mindfulness is often most effective when paired with tools that help your body settle down enough to actually use it.
    </p>

    <p>
      Some people find sound-based relaxation programs helpful before sleep, journaling, grounding exercises, or stressful workdays.
    </p>

    <p>
      If you want an additional calming support tool alongside the book, Brain Song may be worth exploring.
    </p>

    <p>
      <a href="https://0f7e1h0plexlp7x4v1ym28o595.hop.clickbank.net/?tid=workplacebookpage"
         target="_blank"
         rel="nofollow sponsored noopener"
         class="affiliate-btn">Explore Brain Song</a>
    </p>

    <p class="affiliate-disclosure">
      Disclosure: This page may include affiliate links, which means we may earn a commission at no extra cost to you.
    </p>

  </div>
</section>
    <section class="section">
      <div class="card section-card">
        <h2>Frequently asked questions</h2>

        <div class="faq">
          <h3>Is this a physical book?</h3>
          <p>No. This is a digital PDF download delivered after checkout.</p>
        </div>

        <div class="faq">
          <h3>Is this only for veterans?</h3>
          <p>No. It is also for trauma survivors and professionals dealing with chronic stress or workplace-triggered symptoms.</p>
        </div>

        <div class="faq">
          <h3>Do I need experience with mindfulness?</h3>
          <p>No. The guide is designed to be practical and accessible, including for people who are new to mindfulness.</p>
        </div>

        <div class="faq">
          <h3>Is this therapy or medical treatment?</h3>
          <p>No. It is a self-help informational guide and not a substitute for therapy, diagnosis, or medical care.</p>
        </div>
      </div>
    </section>

    <section class="section">
      <div class="card final-cta">
        <h2>Start regaining control today.</h2>
        <p>
          You do not have to stay stuck in survival mode at work. This guide gives you practical ways to respond with more steadiness and less overwhelm.
        </p>
        <div class="price">$19.00</div>
        <button id="buyBtnBottom" class="btn" type="button" data-checkout-button="true" data-product-slug="workplace-trauma-book">Get Instant Access</button>
      </div>
    </section>
  </div>

  <div class="sticky-mobile-cta">
    <div class="wrap-inner">
      <button id="buyBtnMobile" class="btn" type="button" data-checkout-button="true" data-product-slug="workplace-trauma-book">Get Instant PDF Access — $19.00</button>
    </div>
  </div>

  <script src="/assets/js/checkout.js?v=20260530"></script>

<!--- add session and visit ID --->
<cfif structKeyExists(request, "csvLoggingEnabled") AND request.csvLoggingEnabled>
<script>
(function () {
  function makeId() {
    return Date.now().toString(36) + "-" + Math.random().toString(36).slice(2, 10);
  }

  // sessionId lasts for this browser/session
  let sessionId = sessionStorage.getItem("sessionId");
  if (!sessionId) {
    sessionId = makeId();
    sessionStorage.setItem("sessionId", sessionId);
  }

  // visitId is unique for this page load
  const visitId = makeId();

  // expose them globally so other scripts can use them
  window.analyticsSessionId = sessionId;
  window.analyticsVisitId = visitId;

  // optional hidden fields if you want to read them from a form later
  window.addEventListener("DOMContentLoaded", function () {
    var sessionField = document.getElementById("analyticsSessionId");
    var visitField = document.getElementById("analyticsVisitId");

    if (sessionField) sessionField.value = sessionId;
    if (visitField) visitField.value = visitId;
  });
})();
</script>
	
<!--- send engagement info --->
<script>
(function () {
  const pageStart = Date.now();
  let hasScrolled = false;
  let maxScrollPercent = 0;
  let sent = false;

  function getScrollPercent() {
    const scrollTop = window.scrollY || window.pageYOffset || document.documentElement.scrollTop || 0;
    const docHeight = Math.max(
      document.body.scrollHeight,
      document.documentElement.scrollHeight
    );
    const winHeight = window.innerHeight || document.documentElement.clientHeight || 0;

    const scrollable = docHeight - winHeight;
    if (scrollable <= 0) return 0;

    return Math.round((scrollTop / scrollable) * 100);
  }

  function updateScroll() {
    hasScrolled = true;
    const pct = getScrollPercent();
    if (pct > maxScrollPercent) {
      maxScrollPercent = pct;
    }
  }

  window.addEventListener("scroll", updateScroll, { passive: true });

  function sendEngagement() {
    if (sent) return;
    sent = true;

    const durationMs = Date.now() - pageStart;
    const data = new URLSearchParams();
    data.append("sessionId", window.analyticsSessionId || "");
    data.append("visitId", window.analyticsVisitId || "");
    data.append("page", window.location.pathname);
    data.append("durationMs", durationMs);
    data.append("scrolled", hasScrolled ? "1" : "0");
    data.append("maxScrollPercent", maxScrollPercent);
    data.append("referrer", document.referrer || "");

    fetch("track-engagement.cfm", {
      method: "POST",
      headers: {
        "Content-Type": "application/x-www-form-urlencoded"
      },
      body: data.toString(),
      keepalive: true
    }).catch(() => {});
  }

  window.addEventListener("beforeunload", sendEngagement);

  document.addEventListener("visibilitychange", function () {
    if (document.visibilityState === "hidden") {
      sendEngagement();
    }
  });

  window.testEngagementSend = sendEngagement;
})();
</script>
</cfif>
</body>
</html>
