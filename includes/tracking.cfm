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
})();
</script>
</cfif>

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
    }).catch(function () {});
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
