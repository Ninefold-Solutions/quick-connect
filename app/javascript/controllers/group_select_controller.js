import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["search", "option", "selected"];

  filter() {
    const query = this.searchTarget.value.trim().toLowerCase();

    this.optionTargets.forEach((option) => {
      const name = option.dataset.name.toLowerCase();
      option.hidden = !name.includes(query);
    });
  }

  change() {
    const selected = Array.from(
      this.element.querySelectorAll('input[name="groups[]"]:checked'),
    );

    this.selectedTarget.replaceChildren(
      ...selected.map((checkbox) => {
        const chip = document.createElement("span");
        chip.className =
          "inline-flex items-center whitespace-nowrap px-2 py-0.5 rounded-sm text-xs font-medium bg-gray-100 text-gray-800 mb-2 border border-gray-200";
        chip.textContent = checkbox.dataset.name;
        return chip;
      }),
    );
  }
}
