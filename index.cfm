<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfsetting showdebugoutput="false">

<cfparam name="form.email" default="">
<cfset signupMessage = "">
<cfset signupError = "">
<cfset host = lCase(cgi.http_host ?: "")>
<cfset appEnv = "prod">
<cfif find("localhost", host) OR find("127.0.0.1", host)>
    <cfset appEnv = "dev">
</cfif>
<cfif structKeyExists(server.system.environment, "APP_ENV") AND len(server.system.environment["APP_ENV"])>
    <cfset appEnv = server.system.environment["APP_ENV"]>
</cfif>
<cfset isProd = appEnv EQ "prod">
<cfset subscriberDsn = "">
<cfif structKeyExists(application, "app") AND structKeyExists(application.app, "config") AND structKeyExists(application.app.config, "dsn")>
    <cfset subscriberDsn = trim(application.app.config.dsn)>
</cfif>
<cfset mailerLiteApiToken = "">
<cfset mailerLiteGroupId = "">

<cfif cgi.request_method EQ "POST" AND structKeyExists(form, "email")>
    <cfset cleanEmail = trim(form.email)>

    <cfif len(cleanEmail) EQ 0>
        <cfset signupError = "Please enter your email address.">
    <cfelseif NOT isValid("email", cleanEmail)>
        <cfset signupError = "Please enter a valid email address.">
    <cfelse>
        <cftry>
            <cfif NOT len(subscriberDsn)>
                <cfthrow type="ConfigurationError" message="Datasource is not configured for subscriber logging.">
            </cfif>

            <cfif isProd>
                <cfif structKeyExists(server.system.environment, "MAILERLITE_API_TOKEN")>
                    <cfset mailerLiteApiToken = trim(server.system.environment["MAILERLITE_API_TOKEN"])>
                </cfif>

                <cfif structKeyExists(server.system.environment, "MAILERLITE_GROUP_ID")>
                    <cfset mailerLiteGroupId = trim(server.system.environment["MAILERLITE_GROUP_ID"])>
                </cfif>

                <cfif NOT len(mailerLiteApiToken) OR NOT len(mailerLiteGroupId)>
                    <cfthrow type="ConfigurationError" message="Production MailerLite configuration is missing required environment variables.">
                </cfif>
            </cfif>

            <!-- Build MailerLite payload -->
            <cfset payload = {
                "email" = cleanEmail,
                "groups" = [ mailerLiteGroupId ],
                "status" = "active"
            }>

            <cfif isProd>
                <!-- Send to MailerLite -->
                <cfhttp
                    url="https://connect.mailerlite.com/api/subscribers"
                    method="post"
                    result="mlResponse">

                    <cfhttpparam type="header" name="Authorization" value="Bearer #mailerLiteApiToken#">
                    <cfhttpparam type="header" name="Content-Type" value="application/json">
                    <cfhttpparam type="body" value="#serializeJSON(payload)#">
                </cfhttp>
            <cfelse>
                <cfset mlResponse = { statusCode = "201 Local Dev" }>
            </cfif>

            <!-- Success -->
            <cfif listFirst(mlResponse.statusCode, " ") EQ "200" OR listFirst(mlResponse.statusCode, " ") EQ "201">
                <cfset signupMessage = "You're on the list.">
                <cfset form.email = "">
			 <!-- LOCAL LOGGING (your backup) -->
    			<cftry>
				<cfquery datasource="#subscriberDsn#">
					INSERT INTO email_subscribers (
						email,
						signup_date,
						source,
						ip_address,
						user_agent
					)
					VALUES (
						<cfqueryparam value="#cleanEmail#" cfsqltype="cf_sql_varchar">,
						GETDATE(),
						<cfqueryparam value="#cgi.script_name#" cfsqltype="cf_sql_varchar">,
						<cfqueryparam value="#cgi.remote_addr#" cfsqltype="cf_sql_varchar">,
						<cfqueryparam value="#left(cgi.http_user_agent, 500)#" cfsqltype="cf_sql_varchar">
					)
				</cfquery>
				<cfcatch></cfcatch>
				</cftry>
            <cfelse>
                <cfset signupError = "Something went wrong. Please try again.">
            </cfif>

        <cfcatch>
            <cfif cfcatch.type EQ "ConfigurationError">
                <cflog file="mindfulnessptsd" type="error" text="#cfcatch.message#">
            </cfif>
            <cfset signupError = "Something went wrong. Please try again.">
        </cfcatch>
        </cftry>
    </cfif>
</cfif>


<!DOCTYPE html>
<html lang="en">

<head>
<!---  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>MindfulnessPTSD.com | Practical Mindfulness Tools for Stress, PTSD, and Workplace Overload</title>
  <meta name="description" content="Practical mindfulness tools for PTSD, stress, and workplace overload. Start with the 3-Minute Reset, free grounding resources, and support by email.">

  <link rel="icon" type="image/png" href="/assets/images/favicon.png?v=1">
  <link rel="stylesheet" href="/assets/css/site.css?v=20260410a">
  <link rel="stylesheet" href="/assets/css/index-home.css?v=20260410a">--->
<cfinclude template="includes/head.cfm"></cfinclude>
</head>
<body class="home-page">

<!---	
<header class="site-header">
  <div class="container header-inner">
    <a class="brand" href="/index.cfm">MindfulnessPTSD.com</a>
    <nav class="nav" aria-label="Primary">
      <a href="/3-minute-reset.cfm">3-Minute Reset</a>
      <a href="/free-resources.cfm">Free Resources</a>
      <a href="/articles.cfm">Articles</a>
      <a href="/store.cfm">Store</a>
      <a href="/reset-list.cfm">Reset List</a>
      <a href="/workplace-trauma-book.cfm">The Book</a>
      <a href="/contact.cfm">Contact</a>
    </nav>
  </div>
</header>
--->
<cfinclude template="includes/header.cfm">
<main>
	
  <section class="hero">
    <div class="container hero-grid">

      <div class="hero-copy">
        <span class="eyebrow">Practical support for real-life stress</span>

        <h1>When your mind won't slow down, start here.</h1>

        <p>
          Practical mindfulness tools for PTSD, stress, and workplace overload -- including fast resets,
          free grounding resources, and simple support you can actually use in real life.
        </p>

        <div class="hero-actions">
          <a class="btn btn-primary" href="/3-minute-reset.cfm">Try the 3-Minute Reset</a>
          <a class="btn btn-secondary" href="/reset-app/">Try the Free Reset App</a>
          <a class="btn btn-secondary" href="/free-resources.cfm">Get Free Resources</a>
          <a class="btn btn-soft" href="/workplace-trauma-book.cfm">When your world won't slow down</a>
        </div>

        <div class="hero-note">
          Start with one small step: a reset, a free tool, or support by email.
        </div>
      </div>

      <div class="hero-panel">
        <div class="hero-graphic" role="img" aria-label="Calm support panel with featured tools">
          <div class="hero-feature-list">
            <div>3-Minute Reset</div>
            <div>Free grounding tools</div>
            <div>Workplace stress support</div>
            <div>Practical help, not fluff</div>
          </div>

          <div class="hero-card">
            <strong>Start small. Get steady. Keep going.</strong>
            <p>Tools for moments when stress is loud, focus is gone, or your system feels overloaded.</p>
          </div>
        </div>
      </div>

    </div>
  </section>

  <section class="section-tight urgent-help">
    <div class="container">
      <div class="urgent-help-box">
        <span class="eyebrow">If you need help now</span>
        <h2>This site is for practical support -- not emergency care.</h2>
        <p>
          If you feel like you might hurt yourself, someone else, or you are in immediate danger,
          please contact emergency services or crisis support right away.
        </p>

        <div class="urgent-help-actions">
          <a class="btn btn-primary" href="tel:988">Call or Text 988</a>
          <a class="btn btn-secondary" href="https://988lifeline.org/" target="_blank" rel="noopener">988 Lifeline</a>
        </div>

        <p class="small-note" style="margin-top:1rem;">
          If you are outside the U.S., contact your local emergency or crisis service.
        </p>
      </div>
    </div>
  </section>

  <section id="reset" class="section-tight">
    <div class="container">
      <div class="callout">
        <span class="eyebrow">Need help right now?</span>
        <h2>Start with a quick reset.</h2>
        <p>
          If your thoughts are racing, your chest is tight, your patience is gone, or your brain feels stuck in
          overdrive, you do not need a perfect routine. You need something simple that works right now.
        </p>
        <p>
          The <strong>3-Minute Reset</strong> is a short grounding exercise designed to help you slow down,
          settle your body, and regain a little control when stress starts taking over.
        </p>

        <div class="hero-actions">
          <a class="btn btn-primary" href="/3-minute-reset.cfm">Start the 3-Minute Reset</a>
          <a class="btn btn-secondary" href="/audio-reset.cfm">Listen to the Audio Version</a>
        </div>

        <div class="small-note">
          No signup required. Just something useful you can use immediately.
        </div>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="section-head">
        <span class="eyebrow">What you'll find here</span>
        <h2>Simple tools for moments that feel anything but simple.</h2>
        <p>
          This site is built around practical tools that help you function when stress, trauma,
          or overload start interfering with daily life.
        </p>
      </div>

      <div class="grid-4">
        <article class="card">
          <h3>Quick Resets</h3>
          <p>
            Short, simple exercises you can use in a few minutes when you feel overwhelmed,
            scattered, or stuck.
          </p>
        </article>

        <article class="card">
          <h3>Grounding Tools</h3>
          <p>
            Free resources to help slow spiraling thoughts, reconnect with the present moment,
            and feel more steady.
          </p>
        </article>

        <article class="card">
          <h3>Practical Mindfulness</h3>
          <p>
            No fluff. No vague "just relax" advice. Just simple methods you can actually use
            at home, at work, or in everyday life.
          </p>
        </article>

        <article class="card">
          <h3>Deeper Support</h3>
          <p>
            If you want something more structured, you can explore the book and longer-form tools
            built for real situations.
          </p>
        </article>
      </div>
    </div>
  </section>

  <section id="resources" class="section">
    <div class="container">
      <div class="section-head">
        <span class="eyebrow">Free tools</span>
        <h2>Practical resources to help you reset.</h2>
        <p>
          Take a few simple tools you can keep and use anytime stress starts climbing.
        </p>
      </div>

      <div class="grid-2">
        <article class="card resource-card">
          <div>
            <div class="resource-thumb thumb-reset"></div>
            <h3>3-Minute Reset</h3>
            <p>
              A fast grounding exercise for moments when your mind or body starts going sideways.
            </p>
          </div>
          <div>
            <a class="btn btn-primary" href="/3-minute-reset.cfm">Open the Reset</a>
          </div>
        </article>

        <article class="card resource-card">
          <div>
            <div class="resource-thumb thumb-grounding"></div>
            <h3>Grounding Checklist</h3>
            <p>
              A simple checklist to help you come back to center when stress starts building.
            </p>
          </div>
          <div>
            <a class="btn btn-primary" href="/grounding-checklist.cfm">Get the Checklist</a>
          </div>
        </article>

        <article class="card resource-card">
          <div>
            <div class="resource-thumb thumb-breathing"></div>
            <h3>Quick Calm Breathing Card</h3>
            <p>
              A short breathing guide you can save, print, or keep nearby for stressful moments.
            </p>
          </div>
          <div>
            <a class="btn btn-primary" href="/quick-calm-breathing.cfm">Get the Breathing Card</a>
          </div>
        </article>

        <article class="card resource-card">
          <div>
            <div class="resource-thumb thumb-workday"></div>
            <h3>Workday Stress Reset</h3>
            <p>
              A practical reset for work pressure, difficult conversations, or mental overload
              halfway through the day.
            </p>
          </div>
          <div>
            <a class="btn btn-primary" href="/workday-stress-reset.cfm">View the Workday Reset</a>
          </div>
        </article>
      </div>
    </div>
  </section>

  <section id="signup" class="section">
    <div class="container signup-wrap">

      <div class="signup-box">
        <span class="eyebrow">Join The Reset Email</span>
        <h2>Get simple reset tools by email.</h2>
        <p>
          Short, practical grounding exercises and stress resets sent to your inbox --
          designed for real life, not ideal life.
        </p>

        <ul>
          <li>Quick calming tools</li>
          <li>Simple grounding exercises</li>
          <li>Practical mindfulness tips</li>
          <li>Occasional updates about new resources and tools</li>
        </ul>

        <form class="signup-form" method="post" action="/index.cfm#signup">
          <label class="sr-only" for="email">Email Address</label>
          <input
            type="email"
            id="email"
            name="email"
            value="<cfoutput>#encodeForHtmlAttribute(form.email)#</cfoutput>"
            placeholder="you@example.com"
            required
          >
          <button class="btn btn-primary" type="submit">Join the Reset Email</button>
        </form>

        <cfif len(signupMessage)>
          <div class="form-message"><cfoutput>#encodeForHtml(signupMessage)#</cfoutput></div>
        </cfif>

        <cfif len(signupError)>
          <div class="form-error"><cfoutput>#encodeForHtml(signupError)#</cfoutput></div>
        </cfif>

        <div class="small-note">
          No spam. No endless sales blasts. Just useful help you can actually use.
        </div>
      </div>

      <aside class="signup-side">
        <h3>What subscribers get</h3>

        <div class="mini-list">
          <div class="mini-item">
            <strong>Fast reset emails</strong>
            <span>Simple tools you can use in just a few minutes.</span>
          </div>

          <div class="mini-item">
            <strong>Grounding support</strong>
            <span>Practical reminders for days when your system feels overloaded.</span>
          </div>

          <div class="mini-item">
            <strong>Resource updates</strong>
            <span>New printable tools, reset cards, and support materials as the site grows.</span>
          </div>
        </div>
      </aside>

    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="section-head">
        <span class="eyebrow">Start where you are</span>
        <h2>You do not have to do everything at once.</h2>
        <p>Just choose what feels most useful today.</p>
      </div>

      <div class="grid-4">
        <article class="card">
          <h3>I need help right now</h3>
          <p>Start with a fast calming tool for stress, tension, or overload.</p>
          <a class="btn btn-primary" href="/3-minute-reset.cfm">Try the 3-Minute Reset</a>
        </article>

        <article class="card">
          <h3>I want free tools</h3>
          <p>Get a few simple resources you can keep and use anytime.</p>
          <a class="btn btn-secondary" href="/free-resources.cfm">See Free Resources</a>
        </article>

        <article class="card">
          <h3>I want something deeper</h3>
          <p>Explore the full book for more structured support and practical techniques.</p>
          <a class="btn btn-secondary" href="/workplace-trauma-book.cfm">Explore the Book</a>
        </article>

        <article class="card">
          <h3>I want resets by email</h3>
          <p>Get short, practical tools delivered to your inbox.</p>
          <a class="btn btn-soft" href="#signup">Join the Reset Email</a>
        </article>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="callout">
        <span class="eyebrow">Built for real-life stress</span>
        <h2>This is not about perfection.</h2>
        <p>
          This site was created for people who do not need another lecture about "self-care."
          It was built for people who need simple, usable tools for real situations: stress that
          shows up in your body, trauma reactions that hit out of nowhere, workplace overload,
          mental spirals, and moments when you just need to get steady again.
        </p>
        <p>
          The goal here is to help you get grounded, functional, and a little more in control.
        </p>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container book-grid">
      <div class="book-cover" role="img" aria-label="Book cover for Mindfulness for PTSD and Workplace Trauma"></div>

      <div>
        <span class="eyebrow">More in-depth support</span>
        <h2>Mindfulness for PTSD and Workplace Trauma</h2>
        <p>
          A practical guide for veterans, trauma survivors, and professionals who need real tools
          to calm stress reactions, interrupt spirals, and stay grounded in daily life.
        </p>
        <p>
          This book is built around simple techniques you can actually use -- whether you are at home,
          at work, or trying to recover after a rough day.
        </p>

        <div class="hero-actions">
          <a class="btn btn-primary" href="/workplace-trauma-book.cfm">View the Book</a>
          <a class="btn btn-secondary" href="/workplace-trauma-book.cfm#inside">Learn More</a>
        </div>
      </div>
    </div>
  </section>

  <section class="section-tight">
    <div class="container">
      <div class="callout text-center">
        <span class="eyebrow">Start small</span>
        <h2>Take what helps. Leave what doesn't.</h2>
        <p>
          You do not need to fix everything today. Start with one small reset,
          one free tool, or one practical step forward.
        </p>

        <div class="hero-actions" style="justify-content:center;">
          <a class="btn btn-primary" href="/3-minute-reset.cfm">Start the 3-Minute Reset</a>
          <a class="btn btn-secondary" href="/free-resources.cfm">Get Free Resources</a>
          <a class="btn btn-soft" href="#signup">Join the Reset Email</a>
        </div>
      </div>
    </div>
  </section>
</main>
<!---
<footer class="footer">
  <div class="container">
    <div class="footer-links">
      <a href="/index.cfm">Home</a>
      <a href="/3-minute-reset.cfm">3-Minute Reset</a>
      <a href="/free-resources.cfm">Free Resources</a>
      <a href="/workplace-trauma-book.cfm">The Book</a>
      <a href="/privacy-policy.cfm">Privacy Policy</a>
      <a href="/contact.cfm">Contact</a>
      <a href="/credits.cfm">Credits</a>
    </div>

    <div class="small-note">
      Practical mindfulness tools for stress, trauma, and daily overwhelm.
    </div>
  </div>
</footer>
--->
<cfinclude template="includes/footer.cfm">
<cfif structKeyExists(request, "csvLoggingEnabled") AND request.csvLoggingEnabled>
<script>
(function () {
  function makeId() {
    return Date.now().toString(36) + "-" + Math.random().toString(36).slice(2, 10);
  }

  let sessionId = sessionStorage.getItem("sessionId");
  if (!sessionId) {
    sessionId = makeId();
    sessionStorage.setItem("sessionId", sessionId);
  }

  const visitId = makeId();

  window.analyticsSessionId = sessionId;
  window.analyticsVisitId = visitId;

  window.addEventListener("DOMContentLoaded", function () {
    var sessionField = document.getElementById("analyticsSessionId");
    var visitField = document.getElementById("analyticsVisitId");

    if (sessionField) sessionField.value = sessionId;
    if (visitField) visitField.value = visitId;
  });
})();
</script>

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

    fetch("/track-engagement.cfm", {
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
<cfinclude template="includes/tracking.cfm">
</body>
</html>
