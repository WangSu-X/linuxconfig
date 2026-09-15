const { MarkdownView, Plugin } = require("obsidian");

module.exports = class SpaceLeaderSidebarPlugin extends Plugin {
  async onload() {
    this.pendingLeader = false;
    this.pendingTimer = null;
    this.vimMode = "normal";
    this.cm = null;
    this.onVimModeChange = this.onVimModeChange.bind(this);
    this.onKeydown = this.onKeydown.bind(this);

    document.addEventListener("keydown", this.onKeydown, true);
    this.register(() => document.removeEventListener("keydown", this.onKeydown, true));
    this.registerEvent(this.app.workspace.on("active-leaf-change", () => this.attachVimModeListener()));
    this.registerEvent(this.app.workspace.on("file-open", () => this.attachVimModeListener()));
    this.app.workspace.onLayoutReady(() => this.attachVimModeListener());
  }

  onunload() {
    this.clearPendingLeader();
    if (this.cm) {
      this.cm.off("vim-mode-change", this.onVimModeChange);
    }
  }

  attachVimModeListener() {
    const cm = this.getCodeMirror();
    if (!cm || cm === this.cm) {
      return;
    }

    if (this.cm) {
      this.cm.off("vim-mode-change", this.onVimModeChange);
    }

    this.cm = cm;
    this.vimMode = "normal";
    this.cm.on("vim-mode-change", this.onVimModeChange);
  }

  onVimModeChange(cm) {
    this.vimMode = cm?.mode || "normal";
    if (this.vimMode !== "normal") {
      this.clearPendingLeader();
    }
  }

  onKeydown(event) {
    if (!this.shouldHandle(event)) {
      this.clearPendingLeader();
      return;
    }

    if (this.pendingLeader) {
      if (event.key.toLowerCase() === "e" && !event.metaKey && !event.ctrlKey && !event.altKey) {
        this.consume(event);
        this.clearPendingLeader();
        this.toggleLeftSidebar();
        return;
      }

      this.clearPendingLeader();
      return;
    }

    if (event.key === " " && !event.metaKey && !event.ctrlKey && !event.altKey && !event.shiftKey) {
      this.consume(event);
      this.pendingLeader = true;
      this.pendingTimer = window.setTimeout(() => this.clearPendingLeader(), 1200);
    }
  }

  shouldHandle(event) {
    if (!this.app.isVimEnabled?.()) {
      return false;
    }

    if (event.isComposing || event.defaultPrevented || this.vimMode !== "normal") {
      return false;
    }

    const view = this.app.workspace.getActiveViewOfType(MarkdownView);
    if (!view) {
      return false;
    }

    const target = event.target;
    return !!target?.closest?.(".cm-editor, .markdown-source-view");
  }

  consume(event) {
    event.preventDefault();
    event.stopPropagation();
    event.stopImmediatePropagation();
  }

  clearPendingLeader() {
    this.pendingLeader = false;
    if (this.pendingTimer) {
      window.clearTimeout(this.pendingTimer);
      this.pendingTimer = null;
    }
  }

  toggleLeftSidebar() {
    const commands = this.app.commands;
    if (commands?.commands?.["app:toggle-left-sidebar"]) {
      commands.executeCommandById("app:toggle-left-sidebar");
      return;
    }

    this.app.workspace.leftSplit?.toggle?.();
  }

  getCodeMirror() {
    const view = this.app.workspace.getActiveViewOfType(MarkdownView);
    return view?.editMode?.editor?.cm?.cm || null;
  }
};
