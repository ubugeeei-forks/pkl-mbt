const button = document.querySelector(".menu-button");
const shell = document.querySelector("#site-shell");
const search = document.querySelector(".search-box input");
const links = Array.from(document.querySelectorAll(".nav-link"));

if (button && shell) {
  button.addEventListener("click", () => {
    const expanded = button.getAttribute("aria-expanded") === "true";
    button.setAttribute("aria-expanded", expanded ? "false" : "true");
    shell.classList.toggle("is-open", !expanded);
  });
}

if (search) {
  search.addEventListener("input", () => {
    const query = search.value.trim().toLowerCase();
    for (const link of links) {
      link.hidden = query.length > 0 && !link.textContent.toLowerCase().includes(query);
    }
  });
}