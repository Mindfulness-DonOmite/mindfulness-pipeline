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
<cfset subscriberDsn = "">
<cfif structKeyExists(application, "app") AND structKeyExists(application.app, "config") AND structKeyExists(application.app.config, "dsn")>
    <cfset subscriberDsn = trim(application.app.config.dsn)>
</cfif>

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

            <cfset signupMessage = "You're on the list.">
            <cfset form.email = "">
        <cfcatch>
            <cfif findNoCase("duplicate", cfcatch.message) OR findNoCase("UNIQUE", cfcatch.message)>
                <cfset signupMessage = "You're already on the list.">
            <cfelse>
                <cfset signupError = "Something went wrong. Please try again.">
            </cfif>
        </cfcatch>
        </cftry>
    </cfif>
</cfif>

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
        <a class="btn btn-secondary" href="/free-resources.cfm">Get Free Resources</a>
        <a class="btn btn-soft" href="/workplace-trauma-book.cfm">When your world won't slow down (book)</a>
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
        <p>Short, simple exercises you can use in a few minutes when you feel overwhelmed, scattered, or stuck.</p>
      </article>

      <article class="card">
        <h3>Grounding Tools</h3>
        <p>Free resources to help slow spiraling thoughts, reconnect with the present moment, and feel more steady.</p>
      </article>

      <article class="card">
        <h3>Practical Mindfulness</h3>
        <p>No fluff. No vague "just relax" advice. Just simple methods you can actually use at home, at work, or in everyday life.</p>
      </article>

      <article class="card">
        <h3>Deeper Support</h3>
        <p>If you want something more structured, you can explore the book and longer-form tools built for real situations.</p>
      </article>
    </div>
  </div>
</section>

<section id="resources" class="section">
  <div class="container">
    <div class="section-head">
      <span class="eyebrow">Free tools</span>
      <h2>Practical resources to help you reset.</h2>
      <p>Take a few simple tools you can keep and use anytime stress starts climbing.</p>
    </div>

    <div class="grid-2">
      <article class="card resource-card">
        <div>
          <div class="resource-thumb thumb-reset"></div>
          <h3>3-Minute Reset</h3>
          <p>A fast grounding exercise for moments when your mind or body starts going sideways.</p>
        </div>
        <div>
          <a class="btn btn-primary" href="/3-minute-reset.cfm">Open the Reset</a>
        </div>
      </article>

      <article class="card resource-card">
        <div>
          <div class="resource-thumb thumb-grounding"></div>
          <h3>Grounding Checklist</h3>
          <p>A simple checklist to help you come back to center when stress starts building.</p>
        </div>
        <div>
          <a class="btn btn-primary" href="/grounding-checklist.cfm">Get the Checklist</a>
        </div>
      </article>

      <article class="card resource-card">
        <div>
          <div class="resource-thumb thumb-breathing"></div>
          <h3>Quick Calm Breathing Card</h3>
          <p>A short breathing guide you can save, print, or keep nearby for stressful moments.</p>
        </div>
        <div>
          <a class="btn btn-primary" href="/quick-calm-breathing.cfm">Get the Breathing Card</a>
        </div>
      </article>

      <article class="card resource-card">
        <div>
          <div class="resource-thumb thumb-workday"></div>
          <h3>Workday Stress Reset</h3>
          <p>A practical reset for work pressure, difficult conversations, or mental overload halfway through the day.</p>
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
