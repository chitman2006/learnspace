// ----- 1. Course data (a real app would load this from a database) -----
const courses = [
  { id: 1, title: "What is Cloud Computing?", category: "Cloud",  minutes: 15 },
  { id: 2, title: "Launching your first EC2 server", category: "Cloud", minutes: 25 },
  { id: 3, title: "Docker in 20 minutes", category: "Cloud", minutes: 20 },
  { id: 4, title: "HTML and CSS basics", category: "Coding", minutes: 30 },
  { id: 5, title: "Intro to Python", category: "Coding", minutes: 40 },
  { id: 6, title: "How the Internet works", category: "Basics", minutes: 15 },
  { id: 7, title: "Linux commands you need", category: "Basics", minutes: 20 }
];

// Ids of courses the learner has finished
const finished = [];
let currentFilter = "all";

// ----- 2. Show courses on the page -----
function showCourses() {
  const list = document.getElementById("course-list");
  list.innerHTML = "";

  courses
    .filter(c => currentFilter === "all" || c.category === currentFilter)
    .forEach(course => {
      const isDone = finished.includes(course.id);
      const row = document.createElement("div");
      row.className = "course" + (isDone ? " done" : "");
      row.innerHTML = `
        <div>
          <h3>${course.title}</h3>
          <small>${course.category} · ${course.minutes} min</small>
        </div>
        <button>${isDone ? "Finished ✓" : "Mark as finished"}</button>
      `;
      row.querySelector("button").addEventListener("click", () => toggleCourse(course.id));
      list.appendChild(row);
    });

  updateProgress();
}

// ----- 3. Mark / unmark a course -----
function toggleCourse(id) {
  const index = finished.indexOf(id);
  if (index === -1) finished.push(id);
  else finished.splice(index, 1);
  showCourses();
}

// ----- 4. Progress bar -----
function updateProgress() {
  const percent = Math.round((finished.length / courses.length) * 100);
  document.getElementById("progress-text").textContent =
    `You have finished ${finished.length} of ${courses.length} courses (${percent}%).`;
  document.getElementById("progress-fill").style.width = percent + "%";
}

// ----- 5. Filter buttons -----
document.querySelectorAll(".chip").forEach(chip => {
  chip.addEventListener("click", () => {
    document.querySelectorAll(".chip").forEach(c => c.classList.remove("active"));
    chip.classList.add("active");
    currentFilter = chip.dataset.filter;
    showCourses();
  });
});

// ----- 6. Quick quiz -----
const quiz = {
  question: "Which AWS service gives you a virtual server?",
  options: ["S3", "EC2", "IAM", "Route 53"],
  answer: "EC2"
};

function showQuiz() {
  document.getElementById("quiz-question").textContent = quiz.question;
  const box = document.getElementById("quiz-options");
  quiz.options.forEach(option => {
    const btn = document.createElement("button");
    btn.textContent = option;
    btn.addEventListener("click", () => {
      document.getElementById("quiz-result").textContent =
        option === quiz.answer ? "Correct! EC2 = Elastic Compute Cloud." : "Not quite. Try again.";
    });
    box.appendChild(btn);
  });
}

// Start
showCourses();
showQuiz();
