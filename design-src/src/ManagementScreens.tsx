import { useEffect, useRef, useState, type ReactNode } from "react";
import "./management.css";

export type ManagementScreen = "settings" | "quick-statements" | "contexts";

type Entry = {
  id: string;
  text: string;
};

type EntryGroups = Record<string, Entry[]>;

type EditorState = {
  kind: "quick" | "context";
  group: string;
  id?: string;
};

type ActionState = EditorState & {
  text: string;
};

type Props = {
  screen: ManagementScreen;
  quickEnabled: boolean;
  aiEnabled: boolean;
  onToggleQuick: () => void;
  onToggleAi: () => void;
  onBack: () => void;
  onSendStatement: (text: string) => void;
  onChooseContext: (text: string) => void;
};

const quickSeed: EntryGroups = {
  "About me": [
    { id: "about-1", text: "I am deaf, I will type" },
    { id: "about-2", text: "Can you write it down please?" },
    { id: "about-3", text: "Please face me when you speak." },
    { id: "about-4", text: "Please get my attention before speaking." },
  ],
  "At the pharmacy": [
    { id: "pharmacy-1", text: "Do I need a prescription?" },
    { id: "pharmacy-2", text: "How many times a day?" },
    { id: "pharmacy-3", text: "Can I take it with food?" },
    { id: "pharmacy-4", text: "Does it have side effects?" },
    { id: "pharmacy-5", text: "Is there a cheaper option?" },
  ],
  Emergencies: [],
  Directions: [
    { id: "directions-1", text: "Where is the nearest station?" },
    { id: "directions-2", text: "Please show me on the map." },
    { id: "directions-3", text: "Which way should I go?" },
    { id: "directions-4", text: "Is it within walking distance?" },
  ],
  "Prescription details": [
    { id: "prescription-1", text: "When should I take this medicine?" },
    { id: "prescription-2", text: "How should I store it?" },
  ],
};

const contextSeed: EntryGroups = {
  Health: [
    { id: "health-1", text: "Pharmacy" },
    { id: "health-2", text: "Doctor" },
    { id: "health-3", text: "Dentist" },
  ],
  Travel: [{ id: "travel-1", text: "Taxi" }],
  Money: [{ id: "money-1", text: "Bank" }],
  "Health services": [
    { id: "health-service-1", text: "Hospital" },
    { id: "health-service-2", text: "Urgent care" },
  ],
};

const quickRootSeed = ["About me", "At the pharmacy", "Emergencies", "Directions"];
const contextRootSeed = ["Health", "Travel", "Money"];
const quickNestedSeed: Record<string, string[]> = {
  "At the pharmacy": ["Prescription details"],
};
const contextNestedSeed: Record<string, string[]> = {
  Health: ["Health services"],
};

function loadGroups(key: string, fallback: EntryGroups) {
  try {
    const stored = window.localStorage.getItem(key);
    return stored ? (JSON.parse(stored) as EntryGroups) : fallback;
  } catch {
    return fallback;
  }
}

function loadQuickGroups() {
  const stored = loadGroups("wesal-quick-statements", quickSeed);
  const isPreviousSeed =
    (stored["At the pharmacy"]?.length === 2 && stored.Emergencies?.length === 2) ||
    (stored["About me"]?.length === 3 &&
      stored["At the pharmacy"]?.length === 5 &&
      stored.Directions?.length === 0) ||
    (stored["About me"]?.length === 4 &&
      stored.Directions?.length === 4 &&
      stored.Emergencies?.length === 3);
  const migrated = isPreviousSeed ? quickSeed : stored;
  return {
    ...migrated,
    "Prescription details": migrated["Prescription details"] ?? quickSeed["Prescription details"],
  };
}

function loadGroupStructure(
  key: string,
  roots: string[],
  nested: Record<string, string[]>,
): { roots: string[]; nested: Record<string, string[]> } {
  try {
    const stored = window.localStorage.getItem(key);
    if (!stored) return { roots, nested };
    const parsed = JSON.parse(stored) as {
      roots?: string[];
      nested?: Record<string, string[]>;
    };
    return {
      roots: Array.isArray(parsed.roots) ? parsed.roots : roots,
      nested: parsed.nested && typeof parsed.nested === "object" ? parsed.nested : nested,
    };
  } catch {
    return { roots, nested };
  }
}

function MaterialIcon({ children, filled = false }: { children: string; filled?: boolean }) {
  return (
    <span
      className="material-symbols-rounded"
      aria-hidden="true"
      style={{
        fontVariationSettings: `'FILL' ${filled ? 1 : 0}, 'wght' 500, 'GRAD' 0, 'opsz' 24`,
      }}
    >
      {children}
    </span>
  );
}

function DeviceStatus() {
  return (
    <div className="status-bar" aria-label="Device status">
      <time>9:41</time>
      <div aria-hidden="true">
        <MaterialIcon>signal_cellular_alt</MaterialIcon>
        <MaterialIcon>wifi</MaterialIcon>
        <MaterialIcon filled>battery_horiz_075</MaterialIcon>
      </div>
    </div>
  );
}

function ToggleButton({
  checked,
  label,
  onChange,
  disabled = false,
}: {
  checked: boolean;
  label: string;
  onChange: () => void;
  disabled?: boolean;
}) {
  return (
    <button
      type="button"
      className={`settings-toggle ${checked ? "on" : ""}`}
      aria-label={label}
      aria-pressed={checked}
      disabled={disabled}
      onClick={onChange}
    >
      <span />
    </button>
  );
}

function RowButton({
  icon,
  title,
  subtitle,
  onClick,
  trailing,
}: {
  icon: string;
  title: string;
  subtitle?: string;
  onClick: () => void;
  trailing?: ReactNode;
}) {
  return (
    <button className="management-row" onClick={onClick}>
      <span className="management-row-icon">
        <MaterialIcon filled>{icon}</MaterialIcon>
      </span>
      <span className="management-row-copy">
        <strong>{title}</strong>
        {subtitle && <small>{subtitle}</small>}
      </span>
      {trailing ?? <MaterialIcon>chevron_right</MaterialIcon>}
    </button>
  );
}

export default function ManagementScreens({
  screen,
  quickEnabled,
  aiEnabled,
  onToggleQuick,
  onToggleAi,
  onBack,
  onSendStatement,
  onChooseContext,
}: Props) {
  const [quickGroups, setQuickGroups] = useState<EntryGroups>(loadQuickGroups);
  const [contextGroups, setContextGroups] = useState<EntryGroups>(() =>
    (() => {
      const stored = loadGroups("wesal-contexts", contextSeed);
      return {
        ...stored,
        "Health services": stored["Health services"] ?? contextSeed["Health services"],
      };
    })(),
  );
  const [quickStructure] = useState(() =>
    loadGroupStructure("wesal-quick-group-structure", quickRootSeed, quickNestedSeed),
  );
  const [contextStructure] = useState(() =>
    loadGroupStructure("wesal-context-group-structure", contextRootSeed, contextNestedSeed),
  );
  const [quickRootGroups, setQuickRootGroups] = useState(quickStructure.roots);
  const [contextRootGroups, setContextRootGroups] = useState(contextStructure.roots);
  const [quickNestedGroups, setQuickNestedGroups] = useState<Record<string, string[]>>(
    quickStructure.nested,
  );
  const [contextNestedGroups, setContextNestedGroups] = useState<Record<string, string[]>>(
    contextStructure.nested,
  );
  const [selectedGroup, setSelectedGroup] = useState<string | null>(null);
  const [settingsDetail, setSettingsDetail] = useState<string | null>(null);
  const [action, setAction] = useState<ActionState | null>(null);
  const [deleteTarget, setDeleteTarget] = useState<ActionState | null>(null);
  const [editor, setEditor] = useState<EditorState | null>(null);
  const [editorValue, setEditorValue] = useState("");
  const [editorGroup, setEditorGroup] = useState("");
  const [addMenuOpen, setAddMenuOpen] = useState(false);
  const [newGroupParent, setNewGroupParent] = useState<string | null | undefined>(undefined);
  const [newGroupName, setNewGroupName] = useState("");
  const [arranging, setArranging] = useState(false);
  const [draggedId, setDraggedId] = useState<string | null>(null);
  const [quickSearchOpen, setQuickSearchOpen] = useState(false);
  const [quickSearch, setQuickSearch] = useState("");
  const [signLanguage, setSignLanguage] = useState("ASL");
  const [appearance, setAppearance] = useState("System");
  const [hasAccount, setHasAccount] = useState(true);
  const [plan, setPlan] = useState<"Free" | "Plus">("Free");
  const [toast, setToast] = useState("");
  const holdTimer = useRef<number | null>(null);
  const suppressClick = useRef(false);

  useEffect(() => {
    window.localStorage.setItem("wesal-quick-statements", JSON.stringify(quickGroups));
  }, [quickGroups]);

  useEffect(() => {
    window.localStorage.setItem("wesal-contexts", JSON.stringify(contextGroups));
  }, [contextGroups]);

  useEffect(() => {
    window.localStorage.setItem(
      "wesal-quick-group-structure",
      JSON.stringify({ roots: quickRootGroups, nested: quickNestedGroups }),
    );
  }, [quickRootGroups, quickNestedGroups]);

  useEffect(() => {
    window.localStorage.setItem(
      "wesal-context-group-structure",
      JSON.stringify({ roots: contextRootGroups, nested: contextNestedGroups }),
    );
  }, [contextRootGroups, contextNestedGroups]);

  const baseTitle =
    screen === "settings"
      ? "Settings"
      : screen === "quick-statements"
        ? "Quick Statements"
        : "Contexts";
  const title = settingsDetail ?? selectedGroup ?? baseTitle;

  const goBack = () => {
    if (settingsDetail) {
      setSettingsDetail(null);
      return;
    }
    if (selectedGroup) {
      const nested = screen === "quick-statements" ? quickNestedGroups : contextNestedGroups;
      const parent =
        Object.keys(nested).find((name) => nested[name]?.includes(selectedGroup)) ?? null;
      setSelectedGroup(parent);
      return;
    }
    onBack();
  };

  const openEditor = (kind: "quick" | "context", group: string, entry?: Entry) => {
    setAction(null);
    setAddMenuOpen(false);
    setEditor({ kind, group, id: entry?.id });
    setEditorGroup(group);
    setEditorValue(entry?.text ?? "");
  };

  const saveEditor = () => {
    if (!editor || !editorValue.trim() || !editorGroup) return;
    const setter = editor.kind === "quick" ? setQuickGroups : setContextGroups;
    setter((current) => {
      const next = { ...current };
      if (editor.id) {
        Object.keys(next).forEach((group) => {
          next[group] = next[group].filter((item) => item.id !== editor.id);
        });
      }
      const entry: Entry = {
        id: editor.id ?? `${editor.kind}-${Date.now()}`,
        text: editorValue.trim(),
      };
      next[editorGroup] = [...(next[editorGroup] ?? []), entry];
      return next;
    });
    setEditor(null);
  };

  const confirmDelete = () => {
    if (!deleteTarget) return;
    const setter = deleteTarget.kind === "quick" ? setQuickGroups : setContextGroups;
    setter((current) => ({
      ...current,
      [deleteTarget.group]: current[deleteTarget.group].filter(
        (item) => item.id !== deleteTarget.id,
      ),
    }));
    setDeleteTarget(null);
  };

  const beginHold = (kind: "quick" | "context", group: string, entry: Entry) => {
    suppressClick.current = false;
    holdTimer.current = window.setTimeout(() => {
      suppressClick.current = true;
      openEditor(kind, group, entry);
    }, 550);
  };

  const cancelHold = () => {
    if (holdTimer.current) window.clearTimeout(holdTimer.current);
    holdTimer.current = null;
  };

  const showToast = (message: string) => {
    setToast(message);
    window.setTimeout(() => setToast(""), 1800);
  };

  const createGroup = () => {
    const name = newGroupName.trim();
    if (!name) return;
    const kind = screen === "quick-statements" ? "quick" : "context";
    const groups = kind === "quick" ? quickGroups : contextGroups;
    if (groups[name]) {
      showToast("A group with this name already exists");
      return;
    }
    const groupSetter = kind === "quick" ? setQuickGroups : setContextGroups;
    const rootSetter = kind === "quick" ? setQuickRootGroups : setContextRootGroups;
    const nestedSetter = kind === "quick" ? setQuickNestedGroups : setContextNestedGroups;
    groupSetter((current) => ({ ...current, [name]: [] }));
    if (newGroupParent) {
      nestedSetter((current) => ({
        ...current,
        [newGroupParent]: [...(current[newGroupParent] ?? []), name],
      }));
    } else {
      rootSetter((current) => [...current, name]);
    }
    setNewGroupName("");
    setNewGroupParent(undefined);
  };

  const reorder = <T,>(items: T[], from: number, to: number) => {
    const next = [...items];
    const [moved] = next.splice(from, 1);
    next.splice(to, 0, moved);
    return next;
  };

  const reorderEntries = (kind: "quick" | "context", group: string, targetId: string) => {
    if (!draggedId || draggedId === targetId) return;
    const setter = kind === "quick" ? setQuickGroups : setContextGroups;
    setter((current) => {
      const entries = current[group] ?? [];
      const from = entries.findIndex((entry) => entry.id === draggedId);
      const to = entries.findIndex((entry) => entry.id === targetId);
      if (from < 0 || to < 0) return current;
      return { ...current, [group]: reorder(entries, from, to) };
    });
    setDraggedId(null);
  };

  const reorderGroups = (kind: "quick" | "context", parent: string | null, targetName: string) => {
    if (!draggedId || draggedId === targetName) return;
    const rootSetter = kind === "quick" ? setQuickRootGroups : setContextRootGroups;
    const nestedSetter = kind === "quick" ? setQuickNestedGroups : setContextNestedGroups;
    if (parent) {
      nestedSetter((current) => {
        const names = current[parent] ?? [];
        const from = names.indexOf(draggedId);
        const to = names.indexOf(targetName);
        if (from < 0 || to < 0) return current;
        return { ...current, [parent]: reorder(names, from, to) };
      });
    } else {
      rootSetter((current) => {
        const from = current.indexOf(draggedId);
        const to = current.indexOf(targetName);
        return from < 0 || to < 0 ? current : reorder(current, from, to);
      });
    }
    setDraggedId(null);
  };

  const renderEntry = (entry: Entry, group: string, kind: "quick" | "context") => (
    <div
      className={`entry-card ${arranging ? "arranging" : ""}`}
      draggable={arranging}
      key={entry.id}
      onDragStart={() => setDraggedId(entry.id)}
      onDragOver={(event) => arranging && event.preventDefault()}
      onDrop={() => reorderEntries(kind, group, entry.id)}
    >
      {arranging && (
        <span className="drag-handle" aria-label={`Reorder ${entry.text}`}>
          <MaterialIcon>drag_indicator</MaterialIcon>
        </span>
      )}
      <button
        className="entry-main"
        onPointerDown={() => !arranging && beginHold(kind, group, entry)}
        onPointerUp={cancelHold}
        onPointerCancel={cancelHold}
        onPointerLeave={cancelHold}
        onClick={() => {
          if (arranging) return;
          if (suppressClick.current) {
            suppressClick.current = false;
            return;
          }
          if (kind === "quick") {
            onSendStatement(entry.text);
          } else {
            showToast(`${entry.text} context selected`);
            onChooseContext(entry.text);
          }
        }}
      >
        <span>{entry.text}</span>
      </button>
      {!arranging && (
        <button
          className="entry-actions"
          aria-label={`More options for ${entry.text}`}
          onClick={() => setAction({ kind, group, id: entry.id, text: entry.text })}
        >
          <MaterialIcon>more_vert</MaterialIcon>
        </button>
      )}
    </div>
  );

  const renderGroupRow = (name: string, kind: "quick" | "context", parent: string | null) => {
    const groups = kind === "quick" ? quickGroups : contextGroups;
    const nested = kind === "quick" ? quickNestedGroups : contextNestedGroups;
    const count = (groups[name]?.length ?? 0) + (nested[name]?.length ?? 0);
    return (
      <div
        className={`simple-group-row ${arranging ? "arranging" : ""}`}
        draggable={arranging}
        key={name}
        onDragStart={() => setDraggedId(name)}
        onDragOver={(event) => arranging && event.preventDefault()}
        onDrop={() => reorderGroups(kind, parent, name)}
      >
        {arranging && (
          <span className="drag-handle" aria-label={`Reorder ${name}`}>
            <MaterialIcon>drag_indicator</MaterialIcon>
          </span>
        )}
        <button onClick={() => !arranging && setSelectedGroup(name)}>
          <span>
            <strong>{name}</strong>
            <small>
              {count} {count === 1 ? "item" : "items"}
            </small>
          </span>
          {!arranging && <MaterialIcon>chevron_right</MaterialIcon>}
        </button>
      </div>
    );
  };

  const openAddMenu = () => setAddMenuOpen(true);

  const renderManager = (kind: "quick" | "context") => {
    const isQuick = kind === "quick";
    const groups = isQuick ? quickGroups : contextGroups;
    const roots = isQuick ? quickRootGroups : contextRootGroups;
    const nested = isQuick ? quickNestedGroups : contextNestedGroups;
    const entries = selectedGroup ? (groups[selectedGroup] ?? []) : [];
    const subgroups = selectedGroup ? (nested[selectedGroup] ?? []) : [];
    const parentGroup = selectedGroup
      ? (Object.keys(nested).find((name) => nested[name]?.includes(selectedGroup)) ?? null)
      : null;
    const matchingEntries = Object.entries(groups).flatMap(([group, groupEntries]) =>
      groupEntries
        .filter((entry) => entry.text.toLowerCase().includes(quickSearch.toLowerCase()))
        .map((entry) => ({ ...entry, group })),
    );

    return (
      <>
        <div
          className={`management-scroll ${isQuick ? "quick-scroll" : ""} ${
            selectedGroup && isQuick ? "quick-group-screen" : ""
          }`}
        >
          {isQuick && !selectedGroup && quickSearchOpen && (
            <label className="quick-search">
              <MaterialIcon>search</MaterialIcon>
              <input
                autoFocus
                value={quickSearch}
                onChange={(event) => setQuickSearch(event.target.value)}
                placeholder="Search statements"
              />
              {quickSearch && (
                <button aria-label="Clear search" onClick={() => setQuickSearch("")}>
                  <MaterialIcon>close</MaterialIcon>
                </button>
              )}
            </label>
          )}

          {selectedGroup ? (
            <>
              {isQuick && (
                <>
                  <button className="quick-breadcrumb" onClick={goBack}>
                    {parentGroup ?? "Quick statements"} <MaterialIcon>chevron_right</MaterialIcon>
                  </button>
                  <h1>{selectedGroup}</h1>
                </>
              )}
              {subgroups.length > 0 && (
                <section className="quick-content-section">
                  <h2>Groups</h2>
                  <div className="simple-groups-card">
                    {subgroups.map((name) => renderGroupRow(name, kind, selectedGroup))}
                  </div>
                </section>
              )}
              {entries.length > 0 && (
                <section className="quick-content-section">
                  <h2>
                    {entries.length} {isQuick ? "statements" : "contexts"} in this group
                  </h2>
                  <div className="quick-statements-card">
                    {entries.map((entry) => renderEntry(entry, selectedGroup, kind))}
                  </div>
                </section>
              )}
              {entries.length === 0 && subgroups.length === 0 && (
                <div className="quick-empty-state">
                  <span className="quick-empty-illustration">
                    <span>
                      <MaterialIcon>add</MaterialIcon>
                    </span>
                  </span>
                  <h2>No {isQuick ? "statements" : "contexts"} here yet</h2>
                  <p>Add an item or create a subgroup to organize this group.</p>
                  <button onClick={openAddMenu}>
                    <MaterialIcon>add</MaterialIcon>
                    Add
                  </button>
                </div>
              )}
            </>
          ) : (
            <>
              <section className="quick-content-section">
                <h2>
                  Groups <span>{roots.length}</span>
                </h2>
                <div className="simple-groups-card">
                  {roots.map((name) => renderGroupRow(name, kind, null))}
                </div>
              </section>
              {isQuick && (
                <section className="quick-content-section">
                  <h2>Statements</h2>
                  <div className="quick-statements-card">
                    {(quickSearch ? matchingEntries : matchingEntries.slice(0, 3)).map((entry) =>
                      renderEntry(entry, entry.group, "quick"),
                    )}
                    {quickSearch && matchingEntries.length === 0 && (
                      <p className="quick-no-results">No statements found.</p>
                    )}
                  </div>
                </section>
              )}
            </>
          )}
        </div>
        {!arranging && (
          <button className="management-add quick-add" onClick={openAddMenu}>
            <MaterialIcon>add</MaterialIcon>
            Add
          </button>
        )}
      </>
    );
  };

  const renderSettings = () => {
    if (settingsDetail === "Account") {
      return (
        <div className="management-scroll account-detail">
          <p className="settings-intro">
            Your account is only required for managing a WESAL subscription.
          </p>
          <div className="management-card account-fields">
            <RowButton
              icon="badge"
              title="Name"
              subtitle="Omar Khaled"
              onClick={() => showToast("Name editing opened")}
            />
            <RowButton
              icon="record_voice_over"
              title="Gender"
              subtitle="Male · Sets the text-to-speech voice"
              onClick={() => showToast("Voice settings opened")}
            />
            <RowButton
              icon="mail"
              title="Email"
              subtitle="omar@example.com"
              onClick={() => showToast("Email editing opened")}
            />
            <RowButton
              icon="lock"
              title="Password"
              subtitle="••••••••"
              onClick={() => showToast("Password editing opened")}
            />
          </div>
          <button
            className="settings-secondary-action danger-text"
            onClick={() => {
              setHasAccount(false);
              setPlan("Free");
              setSettingsDetail(null);
            }}
          >
            Log out
          </button>
        </div>
      );
    }

    if (settingsDetail === "Create account" || settingsDetail === "Log in") {
      const creating = settingsDetail === "Create account";
      return (
        <div className="management-scroll auth-screen">
          <div className="auth-intro">
            <span>
              <MaterialIcon filled>{creating ? "person_add" : "login"}</MaterialIcon>
            </span>
            <h2>{creating ? "Create your WESAL account" : "Welcome back"}</h2>
            <p>
              {creating
                ? "Create an account when you are ready to start a subscription."
                : "Log in to manage your account and subscription."}
            </p>
          </div>
          <form
            className="auth-form"
            onSubmit={(event) => {
              event.preventDefault();
              setHasAccount(true);
              setSettingsDetail(null);
              showToast(creating ? "Account created" : "Logged in");
            }}
          >
            {creating && (
              <label>
                Name
                <input required defaultValue="Omar Khaled" autoComplete="name" />
              </label>
            )}
            <label>
              Email
              <input required type="email" placeholder="you@example.com" autoComplete="email" />
            </label>
            <label>
              Password
              <input
                required
                type="password"
                placeholder="Enter your password"
                autoComplete={creating ? "new-password" : "current-password"}
              />
            </label>
            <button type="submit">{creating ? "Create account" : "Log in"}</button>
          </form>
        </div>
      );
    }

    if (settingsDetail === "Plan") {
      return (
        <div className="management-scroll">
          <div className="plan-card large">
            <small>CURRENT PLAN</small>
            <h2>{plan}</h2>
            <p>
              {plan === "Free"
                ? "AI suggestions are unavailable on the Free plan."
                : "Unlimited AI suggestions, with no daily limit."}
            </p>
            {plan === "Free" ? (
              <button
                onClick={() => {
                  setPlan("Plus");
                  showToast("Upgraded to WESAL Plus");
                }}
              >
                Upgrade to Plus
              </button>
            ) : (
              <div className="plan-unlimited">
                <MaterialIcon>all_inclusive</MaterialIcon>
                Unlimited
              </div>
            )}
          </div>
        </div>
      );
    }

    if (settingsDetail === "Sign language") {
      const options = ["ASL", "BSL", "Auslan"];
      return (
        <div className="management-scroll">
          <div className="management-card choice-list">
            {options.map((option) => (
              <button
                key={option}
                className={signLanguage === option ? "selected" : ""}
                onClick={() => setSignLanguage(option)}
              >
                <span>{option}</span>
                {signLanguage === option && <MaterialIcon>check</MaterialIcon>}
              </button>
            ))}
          </div>
        </div>
      );
    }

    return (
      <div className="management-scroll settings-scroll">
        <section className="management-section">
          <h2>Account</h2>
          {hasAccount ? (
            <div className="management-card">
              <RowButton
                icon="person"
                title="Omar Khaled"
                subtitle="Name, voice, email and password"
                onClick={() => setSettingsDetail("Account")}
              />
            </div>
          ) : (
            <div className="guest-account-card">
              <span className="guest-account-icon">
                <MaterialIcon>person</MaterialIcon>
              </span>
              <div>
                <strong>No account</strong>
                <p>An account is only needed for a subscription.</p>
              </div>
              <div className="guest-account-actions">
                <button onClick={() => setSettingsDetail("Create account")}>Create account</button>
                <button onClick={() => setSettingsDetail("Log in")}>Log in</button>
              </div>
            </div>
          )}
        </section>

        <section className="management-section">
          <h2>Plan</h2>
          <div className="plan-card">
            <div>
              <small>PLAN</small>
              <strong>{plan}</strong>
              <p>
                {plan === "Free"
                  ? "AI suggestions unavailable"
                  : "Unlimited AI suggestions · No limit"}
              </p>
            </div>
            <button onClick={() => setSettingsDetail("Plan")}>
              {plan === "Free" ? "Upgrade to Plus" : "View plan"}
            </button>
          </div>
        </section>

        <section className="management-section">
          <h2>Communication</h2>
          <div className="management-card">
            <div className="management-row disabled-row" aria-disabled="true">
              <span className="management-row-icon">
                <MaterialIcon filled>language</MaterialIcon>
              </span>
              <span className="management-row-copy">
                <strong>Language</strong>
                <small>Coming soon</small>
              </span>
              <span className="unavailable-badge">Unavailable</span>
            </div>
            <RowButton
              icon="sign_language"
              title="Sign language"
              subtitle={signLanguage}
              onClick={() => setSettingsDetail("Sign language")}
            />
          </div>
        </section>

        <section className="management-section">
          <h2>Features</h2>
          <div className="feature-list">
            <div className="feature-row">
              <span className="feature-icon quick">
                <MaterialIcon filled>bolt</MaterialIcon>
              </span>
              <span className="feature-copy">
                <strong>Quick statements</strong>
                <small>Show the button and the drawer</small>
              </span>
              <ToggleButton
                checked={quickEnabled}
                label={`${quickEnabled ? "Disable" : "Enable"} Quick statements`}
                onChange={onToggleQuick}
              />
            </div>
            <div className={`feature-row ${plan === "Free" ? "disabled-feature" : ""}`}>
              <span className="feature-icon ai">
                <MaterialIcon filled>auto_awesome</MaterialIcon>
              </span>
              <span className="feature-copy">
                <strong>AI quick statements</strong>
                <small>
                  {plan === "Free"
                    ? "Unavailable on the Free plan"
                    : "Unlimited suggestions from the conversation"}
                </small>
              </span>
              {plan === "Free" ? (
                <span className="unavailable-badge">Unavailable</span>
              ) : (
                <ToggleButton
                  checked={aiEnabled}
                  label={`${aiEnabled ? "Disable" : "Enable"} AI quick statements`}
                  onChange={onToggleAi}
                />
              )}
            </div>
          </div>
        </section>

        <section className="management-section">
          <h2>Appearance</h2>
          <div className="appearance-control">
            {["Light", "Dark", "System"].map((option) => (
              <button
                key={option}
                className={appearance === option ? "selected" : ""}
                onClick={() => setAppearance(option)}
              >
                <MaterialIcon>
                  {option === "Light" ? "light_mode" : option === "Dark" ? "dark_mode" : "devices"}
                </MaterialIcon>
                {option}
              </button>
            ))}
          </div>
        </section>
      </div>
    );
  };

  return (
    <main className="app-shell">
      <section className="conversation management-shell" aria-label={title}>
        <DeviceStatus />
        {screen === "quick-statements" ? (
          <header className="quick-header">
            <div>
              <button aria-label="Back" onClick={goBack}>
                <MaterialIcon>arrow_back</MaterialIcon>
              </button>
              <div className="quick-header-actions">
                {!selectedGroup && !arranging && (
                  <button
                    aria-label={quickSearchOpen ? "Close search" : "Search statements"}
                    onClick={() => {
                      setQuickSearchOpen((open) => !open);
                      if (quickSearchOpen) setQuickSearch("");
                    }}
                  >
                    <MaterialIcon>{quickSearchOpen ? "close" : "search"}</MaterialIcon>
                  </button>
                )}
                <button
                  className="arrange-button"
                  onClick={() => {
                    setArranging((active) => !active);
                    setDraggedId(null);
                  }}
                >
                  {arranging ? "Done" : "Arrange"}
                </button>
              </div>
            </div>
            {!selectedGroup && (
              <>
                <h1>Quick statements</h1>
                <p>Tap to send. Hold to edit.</p>
              </>
            )}
          </header>
        ) : (
          <header className="management-header">
            <button aria-label="Back" onClick={goBack}>
              <MaterialIcon>arrow_back</MaterialIcon>
            </button>
            <div>
              <small>WESAL</small>
              <h1>{title}</h1>
            </div>
            {screen === "contexts" && (
              <button
                className="arrange-button"
                onClick={() => {
                  setArranging((active) => !active);
                  setDraggedId(null);
                }}
              >
                {arranging ? "Done" : "Arrange"}
              </button>
            )}
          </header>
        )}

        {screen === "settings"
          ? renderSettings()
          : renderManager(screen === "quick-statements" ? "quick" : "context")}

        {addMenuOpen && (
          <>
            <button
              className="management-backdrop"
              aria-label="Close add menu"
              onClick={() => setAddMenuOpen(false)}
            />
            <div className="add-menu-sheet" role="dialog" aria-modal="true" aria-label="Add">
              <div className="sheet-handle" />
              <h2>
                Add to{" "}
                {selectedGroup ?? (screen === "quick-statements" ? "Quick statements" : "Contexts")}
              </h2>
              <div>
                <button
                  onClick={() =>
                    openEditor(
                      screen === "quick-statements" ? "quick" : "context",
                      selectedGroup ??
                        (screen === "quick-statements" ? quickRootGroups[0] : contextRootGroups[0]),
                    )
                  }
                >
                  <MaterialIcon>add_comment</MaterialIcon>
                  <span>
                    <strong>Add {screen === "quick-statements" ? "statement" : "context"}</strong>
                    <small>Add an item to this group</small>
                  </span>
                </button>
                <button
                  onClick={() => {
                    setNewGroupParent(selectedGroup);
                    setAddMenuOpen(false);
                  }}
                >
                  <MaterialIcon>create_new_folder</MaterialIcon>
                  <span>
                    <strong>New group</strong>
                    <small>
                      {selectedGroup ? "Create a subgroup here" : "Create a top-level group"}
                    </small>
                  </span>
                </button>
              </div>
            </div>
          </>
        )}

        {newGroupParent !== undefined && (
          <>
            <button
              className="management-backdrop"
              aria-label="Cancel new group"
              onClick={() => setNewGroupParent(undefined)}
            />
            <div className="new-group-sheet" role="dialog" aria-modal="true">
              <div className="sheet-handle" />
              <h2>New group</h2>
              <label>
                Group name
                <input
                  autoFocus
                  value={newGroupName}
                  onChange={(event) => setNewGroupName(event.target.value)}
                  placeholder="Enter a group name"
                  onKeyDown={(event) => {
                    if (event.key === "Enter") createGroup();
                  }}
                />
              </label>
              <div>
                <button onClick={() => setNewGroupParent(undefined)}>Cancel</button>
                <button className="primary" disabled={!newGroupName.trim()} onClick={createGroup}>
                  Create
                </button>
              </div>
            </div>
          </>
        )}

        {action && (
          <>
            <button
              className="management-backdrop"
              aria-label="Close item menu"
              onClick={() => setAction(null)}
            />
            <div className="item-menu">
              <button onClick={() => openEditor(action.kind, action.group, action)}>
                <MaterialIcon>edit</MaterialIcon>
                Edit
              </button>
              <button
                className="danger"
                onClick={() => {
                  setDeleteTarget(action);
                  setAction(null);
                }}
              >
                <MaterialIcon>delete</MaterialIcon>
                Delete
              </button>
            </div>
          </>
        )}

        {deleteTarget && (
          <>
            <button
              className="management-backdrop"
              aria-label="Cancel delete"
              onClick={() => setDeleteTarget(null)}
            />
            <div
              className={`confirm-dialog ${deleteTarget.kind === "quick" ? "quick-confirm-dialog" : ""}`}
              role="alertdialog"
              aria-modal="true"
            >
              <span className="danger-icon">
                <MaterialIcon>delete</MaterialIcon>
              </span>
              <h2>
                {deleteTarget.kind === "quick" ? "Delete this statement?" : "Delete this item?"}
              </h2>
              {deleteTarget.kind === "quick" ? (
                <>
                  <blockquote>“{deleteTarget.text}”</blockquote>
                  <p>It will be removed from “{deleteTarget.group}”. You can add it again later.</p>
                </>
              ) : (
                <p>“{deleteTarget.text}” will be permanently removed.</p>
              )}
              <div>
                <button onClick={() => setDeleteTarget(null)}>Cancel</button>
                <button className="danger" onClick={confirmDelete}>
                  Delete
                </button>
              </div>
            </div>
          </>
        )}

        {editor && (
          <>
            <button
              className="management-backdrop"
              aria-label="Close editor"
              onClick={() => setEditor(null)}
            />
            <div className={`editor-sheet ${editor.kind === "quick" ? "quick-editor-sheet" : ""}`}>
              {editor.kind === "quick" ? (
                <div className="quick-sheet-heading">
                  <h2>{editor.id ? "Edit" : "Add"} statement</h2>
                  <button aria-label="Close editor" onClick={() => setEditor(null)}>
                    <MaterialIcon>close</MaterialIcon>
                  </button>
                </div>
              ) : (
                <>
                  <div className="sheet-handle" />
                  <h2>{editor.id ? "Edit" : "Add"} context</h2>
                </>
              )}
              <label className={editor.kind === "quick" ? "quick-text-field" : ""}>
                {editor.kind === "quick" ? "Statement" : "Text"}
                <textarea
                  autoFocus
                  maxLength={editor.kind === "quick" ? 125 : undefined}
                  value={editorValue}
                  onChange={(event) => setEditorValue(event.target.value)}
                  placeholder={editor.kind === "quick" ? "Type a statement" : "Context name"}
                />
                {editor.kind === "quick" && <small>{editorValue.length} / 125 characters</small>}
              </label>
              <label>
                Group
                <select
                  value={editorGroup}
                  onChange={(event) => setEditorGroup(event.target.value)}
                >
                  {Object.keys(editor.kind === "quick" ? quickGroups : contextGroups).map(
                    (group) => (
                      <option key={group}>{group}</option>
                    ),
                  )}
                </select>
              </label>
              <div className="editor-actions">
                <button onClick={() => setEditor(null)}>Cancel</button>
                <button className="primary" onClick={saveEditor} disabled={!editorValue.trim()}>
                  Save
                </button>
              </div>
            </div>
          </>
        )}

        {toast && <div className="management-toast">{toast}</div>}
      </section>
    </main>
  );
}
