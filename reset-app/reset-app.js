const resetLibrary = [
  {
    category: "Anxiety",
    seconds: 30,
    title: "Three Breaths, One Object",
    steps: [
      "Look at one ordinary object nearby\nand keep your eyes there.",
      "Breathe in for a count of three.",
      "Pause for one count.",
      "Breathe out for a count of four.",
      "Repeat that same breath cycle\ntwo more times."
    ]
  },
  {
    category: "Anxiety",
    seconds: 60,
    title: "Make This Moment Smaller",
    steps: [
      "Name where you are\nin one plain sentence.",
      "Put one hand on a surface,\nblanket, chair, or your leg.",
      "Cycle 1: Breathe in for three counts.",
      "Pause for one count.",
      "Breathe out for four counts.",
      "Cycle 2:\nRepeat the same in, pause,\nand out-breath.",
      "Cycle 3:\nRepeat the same in, pause,\nand out-breath.",
      "Cycle 4:\nRepeat the same in, pause,\nand out-breath.",
      "Look at one steady color\nor shape for two breaths.",
      "Name one small next action,\nthen wait for the timer."
    ]
  },
  {
    category: "Anxiety",
    seconds: 180,
    title: "Steady the Space Around You",
    steps: [
      "Round 1:\nLook at one plain object nearby.",
      "Name its color, then pause for one breath.",
      "Name its shape, then pause for one breath.",
      "Name where it sits in the room,\nthen pause for one breath.",
      "Repeat the color, shape, and place sequence\nonce more.",
      "Round 2:\nNotice one place your body touches support.",
      "Press gently into that contact point\nfor three counts.",
      "Release for three counts.",
      "Repeat that press-and-release cycle\nthree more times.",
      "Let your shoulders drop\non the final release.",
      "Round 3: Breathe in for three counts.",
      "Pause for one count.",
      "Breathe out for five counts.",
      "Repeat that breath cycle five more times.",
      "After the last out-breath,\npause for two natural breaths.",
      "Round 4:\nName one sound\nand pause for one breath.",
      "Name one thing you can see\nand pause for one breath.",
      "Name one thing your hands can feel\nand pause for one breath.",
      "Choose one small next action.",
      "Keep waiting until the timer ends\nbefore starting."
    ]
  },
  {
    category: "Anger",
    seconds: 30,
    title: "Create a Clear Pause",
    steps: [
      "Move your hands away from the reply,\ndoor, or decision.",
      "Breathe in for a count of three.",
      "Pause for two counts\nbefore acting.",
      "Breathe out for a count of five\nand unclench your jaw.",
      "Repeat that pause-and-out-breath\ntwo more times."
    ]
  },
  {
    category: "Anger",
    seconds: 60,
    title: "Lower the Heat Before Action",
    steps: [
      "Keep your hands away from the reply,\ndoor, or decision.",
      "Press both feet down,\nor feel your seat under you.",
      "Cycle 1: Breathe in for three counts.",
      "Pause for two counts.",
      "Breathe out for five counts\nand loosen your jaw.",
      "Cycle 2:\nRepeat the same breath\nwhile relaxing your hands.",
      "Cycle 3:\nRepeat the same breath\nwhile lowering your shoulders.",
      "Cycle 4:\nRepeat the same breath\nbefore choosing any action.",
      "Name what happened\nin one plain sentence.",
      "Wait until the timer ends\nbefore speaking, typing, or deciding."
    ]
  },
  {
    category: "Anger",
    seconds: 180,
    title: "Respond With More Room",
    steps: [
      "Phase 1:\nMove your hands away from anything\nyou might use to react.",
      "Press both feet down\nor let your seat take more weight.",
      "Pause for three natural breaths\nbefore doing anything else.",
      "Name where anger is strongest\nin your body.",
      "Pause there for one breath\nwithout acting.",
      "Phase 2:\nTighten both hands gently\nfor two counts.",
      "Release both hands for four counts.",
      "Tighten your shoulders gently\nfor two counts.",
      "Release your shoulders for four counts.",
      "Repeat the hand-and-shoulder release cycle\ntwo more times.",
      "Phase 3:\nBreathe in for three counts.",
      "Pause for two counts.",
      "Breathe out for six counts.",
      "Repeat that breath cycle five more times.",
      "After the last out-breath,\npause for two natural breaths.",
      "Phase 4:\nName what happened\nin one plain sentence.",
      "Pause for one breath after naming it.",
      "Choose one clear sentence\nyou could use later.",
      "Choose whether to wait,\nstep back, or ask for time.",
      "Do not act on that choice\nuntil the timer ends."
    ]
  },
  {
    category: "Overwhelm",
    seconds: 30,
    title: "One Thing for Now",
    steps: [
      "Let your eyes land on one steady spot.",
      "Say quietly, one thing for now.",
      "Breathe in for three counts.",
      "Pause for one count,\nthen breathe out for four counts.",
      "Repeat the phrase and breath cycle\ntwo more times."
    ]
  },
  {
    category: "Overwhelm",
    seconds: 60,
    title: "Sort the Next Minute",
    steps: [
      "Rest your gaze\non one steady point.",
      "Cycle 1: Breathe in for three counts.",
      "Pause for one count.",
      "Breathe out for five counts.",
      "Cycle 2:\nRepeat the same breath\nand lower your shoulders.",
      "Cycle 3:\nRepeat the same breath\nand relax your hands.",
      "Name one thing\nthat needs attention soon.",
      "Pause for one full breath.",
      "Name one thing that can wait.",
      "Choose the smallest useful next step\nand wait for the timer."
    ]
  },
  {
    category: "Overwhelm",
    seconds: 180,
    title: "Park the Extras",
    steps: [
      "Phase 1:\nPut both feet down\nor feel your body supported.",
      "Breathe in for three counts.",
      "Pause for one count.",
      "Breathe out for five counts.",
      "Repeat that breath cycle four more times.",
      "Pause for two natural breaths\nafter the last cycle.",
      "Phase 2:\nName the first thing pulling at you,\nthen pause for one breath.",
      "Name the second thing pulling at you,\nthen pause for one breath.",
      "Name the third thing pulling at you,\nthen pause for one breath.",
      "Say quietly,\nthese can be listed,\nnot solved.",
      "Look back to one steady spot\nfor two breaths.",
      "Phase 3:\nChoose one item that belongs next.",
      "Name why it is next:\ntime, need, or usefulness.",
      "Pause for one breath before continuing.",
      "Name one item that can wait.",
      "Name one item that needs input,\ntime, or a decision.",
      "Phase 4:\nChoose the first physical step\nfor the next item.",
      "Picture doing only that step\nfor three breaths.",
      "Take one final in, pause, and out-breath.",
      "Begin only when the timer ends."
    ]
  },
  {
    category: "Focus",
    seconds: 30,
    title: "Find the Next Task",
    steps: [
      "Look at the thing\nyou are about to work on.",
      "Name the next task in seven words or fewer.",
      "Breathe in for three counts,\npause,\nthen breathe out for four counts.",
      "Repeat that breath once\nwhile looking at the task.",
      "Name the first small action\nand wait for the timer."
    ]
  },
  {
    category: "Focus",
    seconds: 60,
    title: "One Task, One Step",
    steps: [
      "Let your hands pause before you begin.",
      "Look at the task or tool\nin front of you.",
      "Name the one task you are choosing.",
      "Cycle 1:\nBreathe in for three counts,\npause,\nand breathe out for four counts.",
      "Cycle 2:\nRepeat the same breath\nwhile keeping your eyes on the task.",
      "Cycle 3:\nRepeat the same breath\nand let extra thoughts pass.",
      "Name the first step in plain words.",
      "Pause for one full breath after naming it.",
      "Move or ignore one distraction\nif possible.",
      "Begin only when the timer ends."
    ]
  },
  {
    category: "Focus",
    seconds: 180,
    title: "Build a Small Focus Window",
    steps: [
      "Phase 1:\nPut your attention on the work surface,\nscreen, or page.",
      "Name the one task for this focus window.",
      "Pause for one full breath after naming it.",
      "Name why it matters\nfor the next few minutes.",
      "Pause again for one full breath.",
      "Phase 2:\nChoose the first visible action.",
      "Make it smaller\nif it still feels too broad.",
      "Name the tool, file, page,\nor message you need.",
      "Move one unrelated item aside\nif possible.",
      "Look back to the task for two breaths.",
      "Phase 3:\nBreathe in for three counts.",
      "Pause for one count.",
      "Breathe out for five counts.",
      "Repeat that breath cycle five more times.",
      "Each time attention wanders,\nreturn to the first visible action.",
      "Phase 4:\nPicture starting that action\nfor three breaths.",
      "Name what done with this first step\nwould look like.",
      "Choose where your cursor,\nhands, or eyes go first.",
      "Take one final in, pause, and out-breath.",
      "Begin only when the timer ends."
    ]
  },
  {
    category: "Sleep",
    seconds: 30,
    title: "Let the Body Do Less",
    steps: [
      "Let your body settle\ninto the bed or resting place.",
      "Breathe in for three counts.",
      "Pause softly for one count.",
      "Breathe out for five counts\nand let your jaw loosen.",
      "Repeat that breath cycle two more times\nif comfortable."
    ]
  },
  {
    category: "Sleep",
    seconds: 60,
    title: "No Need to Force Rest",
    steps: [
      "Stay lying down or resting\nwhere you are.",
      "Let your eyes close or soften\nif comfortable.",
      "Cycle 1: Breathe in for three counts.",
      "Pause softly for one count.",
      "Breathe out for five counts\nand soften your forehead.",
      "Cycle 2:\nRepeat the same breath\nand loosen your jaw.",
      "Cycle 3:\nRepeat the same breath\nand lower your shoulders.",
      "Cycle 4:\nRepeat the same breath\nand let your hands rest.",
      "Pause for two natural breaths.",
      "Let the bed or resting place\nhold your weight."
    ]
  },
  {
    category: "Sleep",
    seconds: 180,
    title: "Slow the Room Down",
    steps: [
      "Phase 1:\nStay lying down or resting\nin a position that works for you.",
      "Let your eyes close or rest\non one dim place.",
      "Notice the fabric under your body\nfor two breaths.",
      "Notice the temperature of the room or bedding\nfor two breaths.",
      "Notice one quiet sound\nor the quiet between sounds\nfor two breaths.",
      "Phase 2:\nBreathe in for three counts.",
      "Pause softly for one count.",
      "Breathe out for five counts\nand soften your forehead.",
      "Repeat the same breath\nand loosen your jaw.",
      "Repeat the same breath\nand lower your shoulders.",
      "Repeat the same breath\nand let your hands be heavy.",
      "Phase 3:\nNotice your back, hips,\nor legs touching the bed.",
      "Let that contact take more weight\nfor three breaths.",
      "Relax your toes for one full breath\nif comfortable.",
      "Relax your fingers for one full breath\nif comfortable.",
      "Let your breathing return to its natural pace\nfor three breaths.",
      "Phase 4:\nIf a thought appears,\nname it thinking.",
      "Return to the bed or blanket\nfor two breaths.",
      "Take one final in, pause, and out-breath.",
      "Let the timer finish\nbefore changing position."
    ]
  },
  {
    category: "Work Stress",
    seconds: 30,
    title: "Step Back From the Screen",
    steps: [
      "Move your hands away\nfrom the keyboard or phone.",
      "Look at something farther away\nthan the screen.",
      "Breathe in for three counts,\npause,\nand breathe out for five counts.",
      "Repeat that breath once\nwhile dropping your shoulders.",
      "Wait for the timer before the next click,\nreply, or question."
    ]
  },
  {
    category: "Work Stress",
    seconds: 60,
    title: "Reset the Workload",
    steps: [
      "Sit back or plant your feet\nunder the desk.",
      "Move your hands away\nfrom the keyboard or phone.",
      "Cycle 1: Breathe in for three counts.",
      "Pause for one count.",
      "Breathe out for five counts\nand lower your shoulders.",
      "Cycle 2:\nRepeat the same breath\nwhile looking beyond the screen.",
      "Cycle 3:\nRepeat the same breath\nbefore deciding what is next.",
      "Name what is actually yours\nto do next.",
      "Name what needs input, time,\nor another decision.",
      "Wait for the timer\nbefore returning to the screen."
    ]
  },
  {
    category: "Work Stress",
    seconds: 180,
    title: "Pressure to Priority",
    steps: [
      "Phase 1:\nSit back enough to feel\nthe chair or floor.",
      "Move your hands away from the keyboard,\nmouse, or phone.",
      "Look at one object\nthat is not the screen\nfor two breaths.",
      "Breathe in for three counts.",
      "Pause for one count.",
      "Breathe out for five counts.",
      "Repeat that breath cycle four more times.",
      "Phase 2:\nName the pressure in plain words.",
      "Pause for one full breath after naming it.",
      "Name whether it is deadline, conflict,\nuncertainty, workload, or waiting.",
      "Name what is actually yours\nto do.",
      "Name what needs another person,\nmore time, or a clearer decision.",
      "Phase 3:\nChoose one next work action.",
      "Make it small enough\nto start in two minutes.",
      "Pause for two breaths\nwhile holding only that step in mind.",
      "Name the first place your cursor\nor attention needs to go.",
      "Phase 4:\nChoose a practical boundary\nif needed.",
      "Pause for one breath\nbefore deciding whether to reply.",
      "Take one final in, pause, and out-breath.",
      "Return to work only\nwhen the timer ends."
    ]
  },
  {
    category: "Grounding",
    seconds: 30,
    title: "Contact Points",
    steps: [
      "Notice two places your body touches\nsomething steady.",
      "Press gently into one contact point\nfor three counts.",
      "Release for three counts.",
      "Repeat that press-and-release cycle\ntwo more times.",
      "Name one color, one shape, and one sound."
    ]
  },
  {
    category: "Grounding",
    seconds: 60,
    title: "Here, Now, Nearby",
    steps: [
      "Name where you are in plain words.",
      "Press gently into one contact point\nfor three counts.",
      "Release for three counts.",
      "Repeat that press-and-release cycle\ntwo more times.",
      "Breathe in for three counts.",
      "Pause for one count.",
      "Breathe out for five counts.",
      "Name three things you can see,\npausing after each one.",
      "Name two things you can feel,\npausing after each one.",
      "Name one small action\nconnected to this moment."
    ]
  },
  {
    category: "Grounding",
    seconds: 180,
    title: "Return to the Room",
    steps: [
      "Round 1:\nSlowly look at the space around you.",
      "Name one neutral thing you can see,\nthen pause for one breath.",
      "Name a second neutral thing you can see,\nthen pause for one breath.",
      "Name a third neutral thing you can see,\nthen pause for one breath.",
      "Repeat those three things once more\nin the same order.",
      "Round 2:\nNotice one contact point\nin your body.",
      "Press gently into that contact point\nfor three counts.",
      "Release for three counts.",
      "Repeat that press-and-release cycle\nthree more times.",
      "Notice a second contact point\nand pause for two breaths.",
      "Round 3: Breathe in for three counts.",
      "Pause for one count.",
      "Breathe out for five counts.",
      "Repeat that breath cycle five more times.",
      "Let your eyes stay connected to the room\nafter the last breath.",
      "Round 4:\nName one color\nand pause for one breath.",
      "Name one shape\nand pause for one breath.",
      "Name one sound or quiet detail\nand pause for one breath.",
      "Name the place you are in.",
      "Choose the next small action\nand wait for the timer."
    ]
  }
];

const categories = ["Anxiety", "Anger", "Overwhelm", "Focus", "Sleep", "Work Stress", "Grounding"];
const lengthLabels = {
  30: "30 seconds",
  60: "1 minute",
  180: "3 minutes"
};
const savedResetsKey = "resetNowSavedResets";
const moreResetsUrl = "/#signup";

const state = {
  mode: "daily",
  customCategory: "Anxiety",
  seconds: 60,
  remaining: 60,
  timerId: null,
  endAt: null,
  activeReset: null
};

const modeButtons = document.querySelectorAll("[data-mode]");
const customOptions = document.querySelector("#customOptions");
const categoryGrid = document.querySelector("#categoryGrid");
const lengthButtons = document.querySelectorAll("[data-seconds]");
const resetCategory = document.querySelector("#resetCategory");
const resetDuration = document.querySelector("#resetDuration");
const resetTitle = document.querySelector("#resetTitle");
const resetSteps = document.querySelector("#resetSteps");
const timerRing = document.querySelector("#timerRing");
const timeRemaining = document.querySelector("#timeRemaining");
const timerLabel = document.querySelector("#timerLabel");
const timerStatus = document.querySelector("#timerStatus");
const timerMessage = document.querySelector("#timerMessage");
const startButton = document.querySelector("#startButton");
const resetButton = document.querySelector("#resetButton");
const completionArea = document.querySelector("#completionArea");
const completeMessage = document.querySelector("#completeMessage");
const anotherResetButton = document.querySelector("#anotherResetButton");
const saveResetButton = document.querySelector("#saveResetButton");
const saveMessage = document.querySelector("#saveMessage");
const completionEmailMessage = document.querySelector("#completionEmailMessage");
const completionEmailButton = document.querySelector("#completionEmailButton");
const emailListButton = document.querySelector("#emailListButton");

function dailyCategory() {
  const dayIndex = new Date().getDay();
  return categories[dayIndex % categories.length];
}

function findReset(category, seconds) {
  return resetLibrary.find((reset) => reset.category === category && reset.seconds === seconds);
}

function generalDailyReset() {
  const category = dailyCategory();
  return findReset(category, state.seconds) || findReset(category, 60) || findReset("Grounding", 60) || resetLibrary[0];
}

function formatTime(totalSeconds) {
  const minutes = Math.floor(totalSeconds / 60);
  const seconds = totalSeconds % 60;
  return `${String(minutes).padStart(2, "0")}:${String(seconds).padStart(2, "0")}`;
}

function setChecked(buttons, activeButton) {
  buttons.forEach((button) => {
    const isActive = button === activeButton;
    button.classList.toggle("is-selected", isActive);
    button.setAttribute("aria-checked", String(isActive));
    button.tabIndex = isActive ? 0 : -1;
  });
}

function handleRadioKeydown(event, buttons) {
  const radioButtons = Array.from(buttons);
  const currentIndex = radioButtons.indexOf(event.currentTarget);
  let nextIndex = currentIndex;

  if (event.key === "ArrowRight" || event.key === "ArrowDown") {
    nextIndex = (currentIndex + 1) % radioButtons.length;
  } else if (event.key === "ArrowLeft" || event.key === "ArrowUp") {
    nextIndex = (currentIndex - 1 + radioButtons.length) % radioButtons.length;
  } else if (event.key === "Home") {
    nextIndex = 0;
  } else if (event.key === "End") {
    nextIndex = radioButtons.length - 1;
  } else {
    return;
  }

  event.preventDefault();
  radioButtons[nextIndex].focus();
  radioButtons[nextIndex].click();
}

function renderCategoryButtons() {
  const fragment = document.createDocumentFragment();

  categories.forEach((category) => {
    const button = document.createElement("button");
    button.type = "button";
    button.className = "category-button";
    button.dataset.category = category;
    button.setAttribute("role", "radio");
    button.setAttribute("aria-checked", String(category === state.customCategory));
    button.tabIndex = category === state.customCategory ? 0 : -1;
    button.textContent = category;

    if (category === state.customCategory) {
      button.classList.add("is-selected");
    }

    button.addEventListener("click", () => {
      const isChanging = state.customCategory !== category;
      const timerWasRunning = Boolean(state.timerId) && isChanging;
      state.customCategory = category;
      setChecked(document.querySelectorAll("[data-category]"), button);

      if (isChanging) {
        renderResetAfterChoiceChange(timerWasRunning);
      }
    });
    button.addEventListener("keydown", (event) => {
      handleRadioKeydown(event, document.querySelectorAll("[data-category]"));
    });

    fragment.appendChild(button);
  });

  categoryGrid.appendChild(fragment);
}

function updateTimerDisplay() {
  const elapsed = state.seconds - state.remaining;
  const progress = state.seconds === 0 ? 0 : Math.min(360, (elapsed / state.seconds) * 360);

  timeRemaining.textContent = formatTime(state.remaining);
  timerRing.style.setProperty("--progress", `${progress}deg`);
}

function announceTimerStatus(message) {
  timerStatus.textContent = message;
}

function showTimerMessage(message) {
  timerMessage.textContent = message;
  timerMessage.hidden = false;
}

function clearTimerMessage() {
  timerMessage.hidden = true;
  timerMessage.textContent = "";
}

function focusWithoutScroll(element) {
  try {
    element.focus({ preventScroll: true });
  } catch (error) {
    element.focus();
  }
}

function revealCompletionArea() {
  window.requestAnimationFrame(() => {
    completionArea.scrollIntoView({ block: "nearest", behavior: "smooth" });
    focusWithoutScroll(completionArea);
  });
}

function hideCompletion() {
  completionArea.hidden = true;
  saveMessage.hidden = true;
  saveMessage.textContent = "";
  completionEmailMessage.hidden = true;
  completionEmailMessage.textContent = "";
}

function stopTimer(label = "Ready", statusMessage = "Timer ready.") {
  clearInterval(state.timerId);
  state.timerId = null;
  state.endAt = null;
  timerLabel.textContent = label;
  startButton.textContent = state.remaining === state.seconds ? "Start" : "Resume";
  clearTimerMessage();
  announceTimerStatus(statusMessage);
}

function resetTimer(statusMessage = "Timer reset and ready.", visibleMessage = "") {
  clearInterval(state.timerId);
  state.timerId = null;
  state.endAt = null;
  state.remaining = state.seconds;
  timerLabel.textContent = "Ready";
  startButton.textContent = "Start";
  hideCompletion();
  updateTimerDisplay();
  if (visibleMessage) {
    showTimerMessage(visibleMessage);
  } else {
    clearTimerMessage();
  }
  announceTimerStatus(statusMessage);
}

function completeTimer() {
  clearInterval(state.timerId);
  state.timerId = null;
  state.endAt = null;
  state.remaining = 0;
  updateTimerDisplay();
  timerLabel.textContent = "Complete";
  startButton.textContent = "Start Again";
  completeMessage.textContent = "Reset complete. You took a real pause. Notice what feels a little steadier before you move on.";
  completionArea.hidden = false;
  clearTimerMessage();
  announceTimerStatus("Timer complete.");
  revealCompletionArea();
}

function tickTimer() {
  const secondsLeft = Math.max(0, Math.ceil((state.endAt - Date.now()) / 1000));
  state.remaining = secondsLeft;
  updateTimerDisplay();

  if (secondsLeft === 0) {
    completeTimer();
  }
}

function startTimer() {
  if (state.timerId) {
    stopTimer("Paused", "Timer paused.");
    return;
  }

  if (state.remaining === 0) {
    state.remaining = state.seconds;
  }

  hideCompletion();
  clearTimerMessage();
  timerLabel.textContent = "In progress";
  startButton.textContent = "Pause";
  state.endAt = Date.now() + state.remaining * 1000;
  announceTimerStatus("Timer started.");
  tickTimer();
  state.timerId = setInterval(tickTimer, 250);
}

function saveCurrentReset() {
  const savedReset = {
    category: state.activeReset.category,
    seconds: state.activeReset.seconds,
    title: state.activeReset.title,
    steps: state.activeReset.steps,
    savedAt: new Date().toISOString()
  };

  try {
    const currentValue = localStorage.getItem(savedResetsKey);
    let savedResets = [];

    if (currentValue) {
      try {
        const parsedValue = JSON.parse(currentValue);
        savedResets = Array.isArray(parsedValue) ? parsedValue : [];
      } catch (error) {
        savedResets = [];
      }
    }

    const isAlreadySaved = savedResets.some((reset) => {
      return reset
        && reset.category === savedReset.category
        && reset.seconds === savedReset.seconds
        && reset.title === savedReset.title;
    });

    if (isAlreadySaved) {
      saveMessage.textContent = "This reset is already saved.";
    } else {
      savedResets.unshift(savedReset);
      localStorage.setItem(savedResetsKey, JSON.stringify(savedResets.slice(0, 20)));
      saveMessage.textContent = "Saved on this device.";
    }
  } catch (error) {
    saveMessage.textContent = "This browser could not save the reset right now.";
  }

  saveMessage.hidden = false;
}

function goToMoreResets() {
  window.location.href = moreResetsUrl;
}

function renderReset(statusMessage = "Timer ready.", visibleMessage = "") {
  const activeCategory = state.mode === "daily" ? dailyCategory() : state.customCategory;
  const matchingReset = findReset(activeCategory, state.seconds);

  state.activeReset = matchingReset || generalDailyReset();
  if (!matchingReset && state.activeReset.seconds !== state.seconds) {
    state.seconds = state.activeReset.seconds;
    const fallbackLengthButton = document.querySelector(`[data-seconds="${state.seconds}"]`);

    if (fallbackLengthButton) {
      setChecked(lengthButtons, fallbackLengthButton);
    }
  }

  resetCategory.textContent = state.mode === "daily" || !matchingReset ? `Daily: ${state.activeReset.category}` : state.activeReset.category;
  resetDuration.textContent = lengthLabels[state.activeReset.seconds];
  resetTitle.textContent = state.activeReset.title;
  resetSteps.replaceChildren();

  state.activeReset.steps.forEach((step) => {
    const item = document.createElement("li");
    item.textContent = step;
    resetSteps.appendChild(item);
  });

  resetTimer(statusMessage, visibleMessage);
}

function renderResetAfterChoiceChange(timerWasRunning) {
  const message = "Timer reset so you can start the new reset.";

  if (timerWasRunning) {
    renderReset(message, message);
  } else {
    renderReset();
  }
}

modeButtons.forEach((button) => {
  button.addEventListener("click", () => {
    const nextMode = button.dataset.mode;
    const isChanging = state.mode !== nextMode;
    const timerWasRunning = Boolean(state.timerId) && isChanging;

    if (!isChanging) {
      return;
    }

    state.mode = nextMode;
    customOptions.hidden = state.mode !== "choose";
    setChecked(modeButtons, button);

    renderResetAfterChoiceChange(timerWasRunning);
  });
  button.addEventListener("keydown", (event) => {
    handleRadioKeydown(event, modeButtons);
  });
});

lengthButtons.forEach((button) => {
  button.addEventListener("click", () => {
    const nextSeconds = Number(button.dataset.seconds);
    const isChanging = state.seconds !== nextSeconds;
    const timerWasRunning = Boolean(state.timerId) && isChanging;

    if (!isChanging) {
      return;
    }

    state.seconds = nextSeconds;
    setChecked(lengthButtons, button);
    renderResetAfterChoiceChange(timerWasRunning);
  });
  button.addEventListener("keydown", (event) => {
    handleRadioKeydown(event, lengthButtons);
  });
});

startButton.addEventListener("click", startTimer);
resetButton.addEventListener("click", () => {
  resetTimer("Timer reset and ready.");
});
anotherResetButton.addEventListener("click", () => {
  resetTimer("Timer reset and ready.");
  startButton.focus();
});
saveResetButton.addEventListener("click", saveCurrentReset);
completionEmailButton.addEventListener("click", goToMoreResets);

emailListButton.addEventListener("click", goToMoreResets);

renderCategoryButtons();
renderReset();
