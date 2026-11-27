import { useEffect, useRef, useState, type ReactNode } from "react";
import ManagementScreens, { type ManagementScreen } from "./ManagementScreens";

type Modality = "Text" | "Speech" | "Sign";
type Turn = "You" | "They";
type Page = "home" | ManagementScreen;
type MediaAccess = "idle" | "requesting" | "granted" | "denied";
type StoredEntry = { id: string; text: string };
type StoredGroups = Record<string, StoredEntry[]>;

const conversations: Array<{ side: Turn; text: string }> = [
  { side: "They", text: "Hi, how can I help you today?" },
  { side: "You", text: "Hi. I am deaf, I will type. I need something for a sore throat." },
  { side: "They", text: "Sure. Is it a dry throat, or do you have a cough too?" },
  { side: "You", text: "Dry. No cough. Since yesterday." },
  { side: "They", text: "These lozenges work well. Take one every three hours." },
];

const suggestions = ["I have a slight fever", "No, I have no allergies"];
const noContextValue = "__none__";
const fallbackQuickGroups: StoredGroups = {
  "About me": [
    { id: "fallback-1", text: "I am deaf, I will type" },
    { id: "fallback-2", text: "Can you write it down please?" },
  ],
  "At the pharmacy": [
    { id: "fallback-3", text: "Do I need a prescription?" },
    { id: "fallback-4", text: "How many times a day?" },
  ],
  Emergencies: [],
  Directions: [],
};
const fallbackQuickRoots = ["About me", "At the pharmacy", "Emergencies", "Directions"];

function Symbol({
  name,
  size = 20,
  filled = false,
}: {
  name: string;
  size?: number;
  filled?: boolean;
}) {
  return (
    <span
      aria-hidden="true"
      className="material-symbols-rounded"
      style={{
        fontSize: size,
        fontVariationSettings: `'FILL' ${filled ? 1 : 0}, 'wght' 500, 'GRAD' 0, 'opsz' 24`,
      }}
    >
      {name}
    </span>
  );
}

const icons = {
  device: <Symbol name="smartphone" size={18} filled />,
  devices: <Symbol name="devices" size={20} filled />,
  qr: <Symbol name="qr_code_2" size={21} />,
  settings: <Symbol name="settings" size={21} filled />,
  menu: <Symbol name="menu" size={22} />,
  keyboard: <Symbol name="keyboard" size={18} filled />,
  mic: <Symbol name="mic" size={19} filled />,
  hand: <Symbol name="sign_language" size={19} filled />,
  bolt: <Symbol name="bolt" size={20} filled />,
  sparkle: <Symbol name="auto_awesome" size={20} filled />,
  send: <Symbol name="send" size={25} filled />,
  swap: <Symbol name="swap_horiz" size={23} />,
  chevron: <Symbol name="keyboard_arrow_down" size={17} />,
  check: <Symbol name="check" size={17} />,
  close: <Symbol name="close" size={20} />,
  person: <Symbol name="person" size={20} filled />,
  signal: <Symbol name="signal_cellular_alt" size={16} />,
  wifi: <Symbol name="wifi" size={16} />,
  battery: <Symbol name="battery_horiz_075" size={18} filled />,
  back: <Symbol name="arrow_back" size={22} />,
  link: <Symbol name="link" size={18} />,
  copy: <Symbol name="content_copy" size={18} />,
  share: <Symbol name="ios_share" size={18} />,
  contexts: <Symbol name="view_cozy" size={20} filled />,
  pause: <Symbol name="pause" size={22} filled />,
  play: <Symbol name="play_arrow" size={22} filled />,
  discard: <Symbol name="delete" size={21} />,
  camera: <Symbol name="videocam" size={26} filled />,
  cameraOff: <Symbol name="videocam_off" size={20} />,
  micOff: <Symbol name="mic_off" size={20} />,
  minimize: <Symbol name="close_fullscreen" size={20} />,
  maximize: <Symbol name="open_in_full" size={20} />,
};

const modalityMeta: Record<Modality, { icon: ReactNode; description: string }> = {
  Text: { icon: icons.keyboard, description: "Type with the keyboard" },
  Speech: { icon: icons.mic, description: "Speak, it becomes text" },
  Sign: { icon: icons.hand, description: "Sign to the camera" },
};

function Splash({ onDone }: { onDone: () => void }) {
  useEffect(() => {
    const timer = window.setTimeout(onDone, 4300);
    return () => window.clearTimeout(timer);
  }, [onDone]);

  return (
    <main className="splash" aria-label="Wisaal is loading">
      <iframe title="Animated Wisaal logo" src="/brand/logo-animation.html" />
    </main>
  );
}

function App() {
  const [showSplash, setShowSplash] = useState(true);
  const [turn, setTurn] = useState<Turn>("You");
  const [modality, setModality] = useState<Modality>("Text");
  const [modalityOpen, setModalityOpen] = useState(false);
  const [menuOpen, setMenuOpen] = useState(false);
  const [qrOpen, setQrOpen] = useState(false);
  const [page, setPage] = useState<Page>("home");
  const [quickOpen, setQuickOpen] = useState(false);
  const [endConversationOpen, setEndConversationOpen] = useState(false);
  const [quickMenuGroups, setQuickMenuGroups] = useState<StoredGroups>(fallbackQuickGroups);
  const [quickMenuRoots, setQuickMenuRoots] = useState(fallbackQuickRoots);
  const [quickMenuNested, setQuickMenuNested] = useState<Record<string, string[]>>({});
  const [quickMenuPath, setQuickMenuPath] = useState<string[]>([]);
  const [aiOpen, setAiOpen] = useState(false);
  const [activeContext, setActiveContext] = useState(noContextValue);
  const [contextOptions, setContextOptions] = useState<string[]>([]);
  const [contextMenuOpen, setContextMenuOpen] = useState(false);
  const [twoDevices, setTwoDevices] = useState(false);
  const [quickEnabled, setQuickEnabled] = useState(true);
  const [aiEnabled, setAiEnabled] = useState(true);
  const [draft, setDraft] = useState("");
  const [voicePaused, setVoicePaused] = useState(false);
  const [signExpanded, setSignExpanded] = useState(true);
  const [microphoneAccess, setMicrophoneAccess] = useState<MediaAccess>("idle");
  const [cameraAccess, setCameraAccess] = useState<MediaAccess>("idle");
  const [signPosition, setSignPosition] = useState({ x: 16, y: 130 });
  const [messages, setMessages] = useState(conversations);
  const menuRef = useRef<HTMLDivElement>(null);
  const messagesRef = useRef<HTMLDivElement>(null);
  const videoRef = useRef<HTMLVideoElement>(null);
  const microphoneStreamRef = useRef<MediaStream | null>(null);
  const cameraStreamRef = useRef<MediaStream | null>(null);
  const dragOffsetRef = useRef({ x: 0, y: 0 });
  const sendHoldTimerRef = useRef<number | null>(null);
  const suppressSendClickRef = useRef(false);

  const releaseMicrophone = () => {
    microphoneStreamRef.current?.getTracks().forEach((track) => track.stop());
    microphoneStreamRef.current = null;
    setMicrophoneAccess("idle");
    setVoicePaused(false);
  };

  const requestMicrophone = async () => {
    if (!navigator.mediaDevices?.getUserMedia) {
      setMicrophoneAccess("denied");
      return;
    }

    setMicrophoneAccess("requesting");
    try {
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true, video: false });
      microphoneStreamRef.current?.getTracks().forEach((track) => track.stop());
      microphoneStreamRef.current = stream;
      stream.getTracks().forEach((track) => {
        track.onended = () => {
          if (microphoneStreamRef.current !== stream) return;
          microphoneStreamRef.current = null;
          setMicrophoneAccess("idle");
          setVoicePaused(false);
        };
      });
      setMicrophoneAccess("granted");
      setVoicePaused(false);
    } catch {
      setMicrophoneAccess("denied");
    }
  };

  const releaseCamera = () => {
    cameraStreamRef.current?.getTracks().forEach((track) => track.stop());
    cameraStreamRef.current = null;
    if (videoRef.current) videoRef.current.srcObject = null;
    setCameraAccess("idle");
    setSignExpanded(true);
  };

  const requestCamera = async () => {
    if (!navigator.mediaDevices?.getUserMedia) {
      setCameraAccess("denied");
      return;
    }

    setCameraAccess("requesting");
    try {
      const stream = await navigator.mediaDevices.getUserMedia({
        video: { facingMode: "user" },
        audio: false,
      });
      cameraStreamRef.current?.getTracks().forEach((track) => track.stop());
      cameraStreamRef.current = stream;
      stream.getTracks().forEach((track) => {
        track.onended = () => {
          if (cameraStreamRef.current !== stream) return;
          cameraStreamRef.current = null;
          if (videoRef.current) videoRef.current.srcObject = null;
          setCameraAccess("idle");
          setSignExpanded(true);
        };
      });
      if (videoRef.current) videoRef.current.srcObject = stream;
      setCameraAccess("granted");
    } catch {
      setCameraAccess("denied");
    }
  };

  useEffect(() => {
    const close = (event: MouseEvent) => {
      if (menuRef.current && !menuRef.current.contains(event.target as Node)) setMenuOpen(false);
    };
    document.addEventListener("mousedown", close);
    return () => document.removeEventListener("mousedown", close);
  }, []);

  useEffect(() => {
    const container = messagesRef.current;
    if (container) {
      container.scrollTo({ top: container.scrollHeight, behavior: "smooth" });
    }
  }, [messages]);

  useEffect(() => {
    microphoneStreamRef.current
      ?.getAudioTracks()
      .forEach((track) => (track.enabled = !voicePaused));
  }, [voicePaused]);

  useEffect(() => {
    if (modality !== "Speech" && microphoneStreamRef.current) releaseMicrophone();
    if (modality !== "Sign" && cameraStreamRef.current) releaseCamera();
    if (modality !== "Text") {
      setAiOpen(false);
      setQuickOpen(false);
      setContextMenuOpen(false);
    }
  }, [modality]);

  useEffect(() => {
    if (turn !== "You" || !aiEnabled) {
      setAiOpen(false);
      setContextMenuOpen(false);
    }
    if (turn !== "You") setQuickOpen(false);
  }, [turn, aiEnabled]);

  useEffect(
    () => () => {
      microphoneStreamRef.current?.getTracks().forEach((track) => track.stop());
      cameraStreamRef.current?.getTracks().forEach((track) => track.stop());
      if (sendHoldTimerRef.current) window.clearTimeout(sendHoldTimerRef.current);
    },
    [],
  );

  if (showSplash) return <Splash onDone={() => setShowSplash(false)} />;

  const selectModality = (next: Modality) => {
    setModality(next);
    setModalityOpen(false);
  };

  const toggleModalityMenu = () => {
    setAiOpen(false);
    setContextMenuOpen(false);
    setModalityOpen((open) => !open);
  };

  const toggleQuick = () => {
    setQuickEnabled((enabled) => {
      if (enabled) setQuickOpen(false);
      return !enabled;
    });
  };

  const toggleAi = () => {
    setAiEnabled((enabled) => {
      if (enabled) setAiOpen(false);
      return !enabled;
    });
  };

  const openAiSuggestions = () => {
    setQuickOpen(false);
    setModalityOpen(false);
    try {
      const stored = window.localStorage.getItem("wesal-contexts");
      const groups = stored
        ? (JSON.parse(stored) as Record<string, Array<{ text?: string } | string>>)
        : {};
      const savedContexts = Array.from(
        new Set(
          Object.values(groups)
            .flat()
            .map((entry) => (typeof entry === "string" ? entry : entry.text))
            .filter((entry): entry is string => Boolean(entry)),
        ),
      );
      setContextOptions(savedContexts);
      if (activeContext !== noContextValue && !savedContexts.includes(activeContext)) {
        setActiveContext(noContextValue);
      }
    } catch {
      setContextOptions([]);
      setActiveContext(noContextValue);
    }
    setContextMenuOpen(false);
    setAiOpen(true);
  };

  const openQuickStatements = () => {
    try {
      const storedGroups = window.localStorage.getItem("wesal-quick-statements");
      const storedStructure = window.localStorage.getItem("wesal-quick-group-structure");
      const groups = storedGroups
        ? (JSON.parse(storedGroups) as StoredGroups)
        : fallbackQuickGroups;
      const structure = storedStructure
        ? (JSON.parse(storedStructure) as {
            roots?: string[];
            nested?: Record<string, string[]>;
          })
        : {};
      setQuickMenuGroups(groups);
      setQuickMenuRoots(Array.isArray(structure.roots) ? structure.roots : Object.keys(groups));
      setQuickMenuNested(
        structure.nested && typeof structure.nested === "object" ? structure.nested : {},
      );
    } catch {
      setQuickMenuGroups(fallbackQuickGroups);
      setQuickMenuRoots(fallbackQuickRoots);
      setQuickMenuNested({});
    }
    setAiOpen(false);
    setContextMenuOpen(false);
    setQuickMenuPath([]);
    setQuickOpen(true);
  };

  const changeTurn = () => setTurn((current) => (current === "You" ? "They" : "You"));

  const sendMessage = () => {
    const text = draft.trim();
    if (!text) return;

    setMessages((current) => [...current, { side: turn, text }]);
    setDraft("");
    changeTurn();
  };

  const beginSendHold = () => {
    suppressSendClickRef.current = false;
    sendHoldTimerRef.current = window.setTimeout(() => {
      suppressSendClickRef.current = true;
      setAiOpen(false);
      setQuickOpen(false);
      setContextMenuOpen(false);
      setEndConversationOpen(true);
    }, 650);
  };

  const cancelSendHold = () => {
    if (sendHoldTimerRef.current) window.clearTimeout(sendHoldTimerRef.current);
    sendHoldTimerRef.current = null;
  };

  const handleSendClick = () => {
    if (suppressSendClickRef.current) {
      suppressSendClickRef.current = false;
      return;
    }
    sendMessage();
  };

  const endConversation = () => {
    releaseMicrophone();
    releaseCamera();
    setMessages([]);
    setDraft("");
    setTurn("You");
    setAiOpen(false);
    setQuickOpen(false);
    setContextMenuOpen(false);
    setEndConversationOpen(false);
  };

  const toggleSignPreview = () => {
    setSignExpanded((expanded) => {
      if (expanded) {
        const boundary = messagesRef.current?.getBoundingClientRect();
        if (boundary) {
          const previewSize = 124;
          setSignPosition({
            x: Math.max(boundary.left, boundary.right - previewSize),
            y: boundary.top + 8,
          });
        }
      }
      return !expanded;
    });
  };

  const inviteLink = "https://wisaal.app/j/4KX-92Q";

  const copyInviteLink = () => {
    void navigator.clipboard?.writeText(inviteLink);
  };

  const shareInviteLink = () => {
    if (navigator.share) {
      void navigator
        .share({
          title: "Join my Wisaal conversation",
          text: "Join my Wisaal conversation on your device.",
          url: inviteLink,
        })
        .catch(() => undefined);
      return;
    }
    copyInviteLink();
  };

  const currentQuickGroup = quickMenuPath.at(-1) ?? null;
  const visibleQuickGroups = currentQuickGroup
    ? (quickMenuNested[currentQuickGroup] ?? [])
    : quickMenuRoots;
  const visibleQuickStatements = currentQuickGroup
    ? (quickMenuGroups[currentQuickGroup] ?? [])
    : Object.values(quickMenuGroups).flat();

  if (page !== "home") {
    return (
      <ManagementScreens
        screen={page}
        quickEnabled={quickEnabled}
        aiEnabled={aiEnabled}
        onToggleQuick={toggleQuick}
        onToggleAi={toggleAi}
        onBack={() => setPage("home")}
        onSendStatement={(text) => {
          setMessages((current) => [...current, { side: turn, text }]);
          changeTurn();
          setPage("home");
        }}
        onChooseContext={() => setPage("home")}
      />
    );
  }

  return (
    <main className="app-shell">
      <section className="conversation" aria-label="Wisaal conversation">
        <div className="status-bar" aria-label="Device status">
          <time>9:41</time>
          <div aria-hidden="true">
            {icons.signal}
            {icons.wifi}
            {icons.battery}
          </div>
        </div>
        <header className="topbar" style={{ paddingTop: 15, paddingBottom: 0 }}>
          <div className="mode-cluster">
            <span className="mode-badge" style={{ background: "#1c251f", color: "#fff" }}>
              {twoDevices ? icons.devices : icons.device}
              <span>{twoDevices ? "Two Devices" : "One Device"}</span>
            </span>
            {!twoDevices && (
              <button
                className="icon-button qr-button"
                aria-label="Show conversation QR code"
                onClick={() => setQrOpen(true)}
              >
                {icons.qr}
              </button>
            )}
          </div>
          <div className="top-actions">
            <button
              className="icon-button"
              aria-label="Settings"
              onClick={() => setPage("settings")}
            >
              {icons.settings}
            </button>
            <div className="menu-wrap" ref={menuRef}>
              <button
                className={`icon-button ${menuOpen ? "active" : ""}`}
                aria-label="Open setup menu"
                aria-expanded={menuOpen}
                onClick={() => setMenuOpen((open) => !open)}
              >
                {icons.menu}
              </button>
              {menuOpen && (
                <>
                  <button
                    className="menu-backdrop"
                    aria-label="Close setup menu"
                    onClick={() => setMenuOpen(false)}
                  />
                  <div className="setup-menu">
                    <small className="setup-menu-label">SETUP</small>
                    <button
                      className="setup-menu-item"
                      disabled={!quickEnabled}
                      onClick={() => {
                        setMenuOpen(false);
                        setPage("quick-statements");
                      }}
                    >
                      <span className="setup-menu-leading">
                        <span className="setup-menu-icon" style={{ borderRadius: 10 }}>
                          {icons.bolt}
                        </span>
                        <span>
                          <strong>Quick statements</strong>
                          <small>
                            {quickEnabled ? "Manage Quick Statements" : "Turned off in Settings"}
                          </small>
                        </span>
                      </span>
                      {!quickEnabled && <span className="off-badge">Off</span>}
                    </button>
                    <button
                      className="setup-menu-item"
                      disabled={!aiEnabled}
                      onClick={() => {
                        setMenuOpen(false);
                        setPage("contexts");
                      }}
                    >
                      <span className="setup-menu-leading">
                        <span className="setup-menu-icon" style={{ borderRadius: 10 }}>
                          {icons.contexts}
                        </span>
                        <span>
                          <strong>Contexts</strong>
                          <small>{aiEnabled ? "Manage Contexts" : "All suggestions are off"}</small>
                        </span>
                      </span>
                      {!aiEnabled && <span className="off-badge">Off</span>}
                    </button>
                  </div>
                </>
              )}
            </div>
          </div>
        </header>

        <div
          className="messages"
          style={{
            alignItems: "center",
            justifyContent: "flex-start",
            paddingTop: 20,
            paddingBottom: 20,
          }}
          aria-live="polite"
          ref={messagesRef}
        >
          {messages.map((message, index) => (
            <article
              key={`${message.side}-${index}`}
              className={`message ${message.side === "You" ? "mine" : ""}`}
            >
              <span>{message.side}</span>
              <p>{message.text}</p>
            </article>
          ))}
        </div>

        <div
          className="deck"
          style={{
            borderTop: "none",
            paddingTop: 0,
            zIndex: modalityOpen ? 30 : 10,
          }}
        >
          {aiOpen && aiEnabled && turn === "You" && modality === "Text" && (
            <div className="deck-ai-menu" role="menu" aria-label="AI suggestions">
              <div className="deck-ai-heading">
                <span>
                  {icons.sparkle}
                  AI suggestions
                </span>
                <button
                  aria-label="Close AI suggestions"
                  onClick={() => {
                    setAiOpen(false);
                    setContextMenuOpen(false);
                  }}
                >
                  {icons.close}
                </button>
              </div>
              <div className="deck-ai-suggestions">
                {suggestions.map((suggestion) => (
                  <button
                    role="menuitem"
                    key={suggestion}
                    onClick={() => {
                      setDraft(suggestion);
                      setAiOpen(false);
                      setContextMenuOpen(false);
                    }}
                  >
                    {suggestion}
                  </button>
                ))}
              </div>
            </div>
          )}
          <div className="deck-controls">
            <div className="turn-modality" style={{ gap: 8 }}>
              <span
                className={`turn ${turn === "They" ? "theirs" : ""}`}
                style={{ borderRadius: 13 }}
                role="status"
              >
                <span className="turn-person-icon" aria-hidden="true">
                  {icons.person}
                  <sup>{turn === "You" ? "1" : "2"}</sup>
                </span>
                <span>{turn}</span>
              </span>
              <div className="modality-control">
                <button
                  className="modality-trigger"
                  style={{ borderLeft: 0, borderRadius: 13 }}
                  onClick={toggleModalityMenu}
                  aria-expanded={modalityOpen}
                >
                  {modalityMeta[modality].icon}
                  <span>{modality}</span>
                  {icons.chevron}
                </button>
                {modalityOpen && (
                  <>
                    <button
                      className="scrim"
                      style={{ background: "rgba(18, 28, 21, 0.28)" }}
                      aria-label="Close modality menu"
                      onClick={() => setModalityOpen(false)}
                    />
                    <div
                      className="modality-menu"
                      style={{
                        left: 0,
                        bottom: 0,
                        width: "calc(100vw - 148px - env(safe-area-inset-right))",
                      }}
                    >
                      <small>Modality</small>
                      {(Object.keys(modalityMeta) as Modality[]).map((item) => (
                        <button
                          key={item}
                          className={modality === item ? "selected" : ""}
                          style={{
                            gridTemplateColumns: "38px 1fr 20px",
                            minHeight: 48,
                            paddingLeft: 5,
                            paddingRight: 5,
                          }}
                          onClick={() => selectModality(item)}
                        >
                          <span className="modality-icon" style={{ background: "transparent" }}>
                            {modalityMeta[item].icon}
                          </span>
                          <strong>{item}</strong>
                          {modality === item && icons.check}
                        </button>
                      ))}
                    </div>
                  </>
                )}
              </div>
            </div>
            {aiEnabled && turn === "You" && modality === "Text" && (
              <div className={`deck-ai-wrap ${aiOpen ? "open" : ""}`}>
                {aiOpen ? (
                  <>
                    <span className="deck-ai-connector" aria-hidden="true" />
                    <button
                      className="deck-ai-context"
                      aria-label="Active AI context"
                      aria-haspopup="listbox"
                      aria-expanded={contextMenuOpen}
                      onClick={() => setContextMenuOpen((open) => !open)}
                    >
                      <span>{activeContext === noContextValue ? "Context" : activeContext}</span>
                      {icons.chevron}
                    </button>
                    {contextMenuOpen && (
                      <>
                        <button
                          className="scrim"
                          aria-label="Close context menu"
                          onClick={() => setContextMenuOpen(false)}
                        />
                        <div className="deck-context-menu" role="listbox" aria-label="AI context">
                          <small>Context</small>
                          {[noContextValue, ...contextOptions].map((context) => (
                            <button
                              role="option"
                              aria-selected={activeContext === context}
                              className={[
                                activeContext === context ? "selected" : "",
                                context === noContextValue ? "no-context-option" : "",
                              ]
                                .filter(Boolean)
                                .join(" ")}
                              key={context}
                              onClick={() => {
                                setActiveContext(context);
                                setContextMenuOpen(false);
                              }}
                            >
                              <span className="modality-icon">{icons.contexts}</span>
                              <strong>{context === noContextValue ? "None" : context}</strong>
                              {activeContext === context && icons.check}
                            </button>
                          ))}
                        </div>
                      </>
                    )}
                  </>
                ) : (
                  <button
                    className="deck-icon deck-ai-button"
                    aria-label="AI generated statements"
                    aria-expanded={false}
                    onClick={openAiSuggestions}
                  >
                    {icons.sparkle}
                  </button>
                )}
              </div>
            )}
          </div>

          {modality === "Text" && (
            <div className="input-row">
              <div className="text-input-wrap">
                <input
                  value={draft}
                  onChange={(event) => setDraft(event.target.value)}
                  onKeyDown={(event) => {
                    if (event.key === "Enter") {
                      event.preventDefault();
                      sendMessage();
                    }
                  }}
                  placeholder="Type a message…"
                  aria-label="Message"
                />
                {quickEnabled && turn === "You" && (
                  <button
                    className={`composer-quick-button ${quickOpen ? "open" : ""}`}
                    aria-label="Quick statements"
                    aria-expanded={quickOpen}
                    onClick={() => {
                      if (quickOpen) {
                        setQuickOpen(false);
                      } else {
                        openQuickStatements();
                      }
                    }}
                  >
                    {icons.bolt}
                  </button>
                )}
              </div>
              <button
                className="send-button"
                style={{ borderRadius: 15 }}
                aria-label="Send message and change turn"
                onPointerDown={beginSendHold}
                onPointerUp={cancelSendHold}
                onPointerCancel={cancelSendHold}
                onPointerLeave={cancelSendHold}
                onContextMenu={(event) => event.preventDefault()}
                onClick={handleSendClick}
              >
                {icons.check}
              </button>
            </div>
          )}

          {modality === "Speech" && (
            <div className="voice-composer">
              {microphoneAccess === "granted" ? (
                <div className="voice-controls">
                  <button
                    className="composer-action"
                    aria-label={voicePaused ? "Resume voice input" : "Pause voice input"}
                    onClick={() => setVoicePaused((paused) => !paused)}
                  >
                    {voicePaused ? icons.play : icons.pause}
                  </button>
                  <button
                    className="composer-action discard"
                    aria-label="Discard voice input"
                    onClick={() => setDraft("")}
                  >
                    {icons.discard}
                  </button>
                  <div
                    className={`voice-signal ${voicePaused ? "paused" : ""}`}
                    aria-label={voicePaused ? "Voice input paused" : "Voice signal"}
                  >
                    {Array.from({ length: 18 }, (_, index) => (
                      <span key={index} style={{ animationDelay: `${index * -55}ms` }} />
                    ))}
                  </div>
                  <button
                    className="composer-action permission-release"
                    aria-label="Release microphone access"
                    onClick={releaseMicrophone}
                  >
                    {icons.micOff}
                  </button>
                </div>
              ) : (
                <div className="media-permission-card">
                  <span className="permission-icon">{icons.mic}</span>
                  <span>
                    <strong>Microphone access</strong>
                    <small>
                      {microphoneAccess === "denied"
                        ? "Permission was denied"
                        : "Required for voice input"}
                    </small>
                  </span>
                  <button
                    onClick={() => void requestMicrophone()}
                    disabled={microphoneAccess === "requesting"}
                  >
                    {microphoneAccess === "requesting"
                      ? "Asking…"
                      : microphoneAccess === "denied"
                        ? "Try again"
                        : "Allow"}
                  </button>
                </div>
              )}
              <div className="transcription-row">
                <input
                  value={draft}
                  onChange={(event) => setDraft(event.target.value)}
                  onKeyDown={(event) => {
                    if (event.key === "Enter") {
                      event.preventDefault();
                      sendMessage();
                    }
                  }}
                  placeholder={voicePaused ? "Voice input paused" : "Live transcription…"}
                  aria-label="Voice transcription"
                />
                <button
                  className="send-button"
                  style={{ borderRadius: 15 }}
                  aria-label="Send voice transcription and change turn"
                  onPointerDown={beginSendHold}
                  onPointerUp={cancelSendHold}
                  onPointerCancel={cancelSendHold}
                  onPointerLeave={cancelSendHold}
                  onContextMenu={(event) => event.preventDefault()}
                  onClick={handleSendClick}
                >
                  {icons.check}
                </button>
              </div>
            </div>
          )}

          {modality === "Sign" && (
            <div className="sign-composer">
              <div
                className={`sign-preview ${signExpanded ? "expanded" : "floating"}`}
                style={
                  signExpanded
                    ? undefined
                    : {
                        left: signPosition.x,
                        top: signPosition.y,
                      }
                }
                onPointerDown={(event) => {
                  if (signExpanded) return;
                  const bounds = event.currentTarget.getBoundingClientRect();
                  dragOffsetRef.current = {
                    x: event.clientX - bounds.left,
                    y: event.clientY - bounds.top,
                  };
                  event.currentTarget.setPointerCapture(event.pointerId);
                }}
                onPointerMove={(event) => {
                  if (signExpanded || !event.currentTarget.hasPointerCapture(event.pointerId))
                    return;
                  const boundary = messagesRef.current?.getBoundingClientRect();
                  if (!boundary) return;
                  const size = event.currentTarget.offsetWidth;
                  const minX = boundary.left;
                  const maxX = Math.max(minX, boundary.right - size);
                  const minY = boundary.top + 8;
                  const maxY = Math.max(minY, boundary.bottom - size - 8);
                  setSignPosition({
                    x: Math.max(minX, Math.min(maxX, event.clientX - dragOffsetRef.current.x)),
                    y: Math.max(minY, Math.min(maxY, event.clientY - dragOffsetRef.current.y)),
                  });
                }}
              >
                <video ref={videoRef} autoPlay muted playsInline />
                {cameraAccess !== "granted" && (
                  <div className="camera-fallback">
                    {icons.camera}
                    <strong>Camera access</strong>
                    <span>
                      {cameraAccess === "denied"
                        ? "Permission was denied"
                        : "Allow camera access for sign input"}
                    </span>
                    <button
                      onPointerDown={(event) => event.stopPropagation()}
                      onClick={() => void requestCamera()}
                      disabled={cameraAccess === "requesting"}
                    >
                      {cameraAccess === "requesting"
                        ? "Asking…"
                        : cameraAccess === "denied"
                          ? "Try again"
                          : "Allow camera"}
                    </button>
                  </div>
                )}
                {cameraAccess === "granted" && (
                  <button
                    className="camera-release-button"
                    aria-label="Release camera access"
                    onPointerDown={(event) => event.stopPropagation()}
                    onClick={releaseCamera}
                  >
                    {icons.cameraOff}
                  </button>
                )}
                {cameraAccess === "granted" && (
                  <button
                    className="preview-size-button"
                    aria-label={
                      signExpanded ? "Minimize camera preview" : "Maximize camera preview"
                    }
                    onPointerDown={(event) => event.stopPropagation()}
                    onClick={toggleSignPreview}
                  >
                    {signExpanded ? icons.minimize : icons.maximize}
                  </button>
                )}
              </div>
              <div className="transcription-row">
                <input
                  value={draft}
                  onChange={(event) => setDraft(event.target.value)}
                  onKeyDown={(event) => {
                    if (event.key === "Enter") {
                      event.preventDefault();
                      sendMessage();
                    }
                  }}
                  placeholder="Sign transcription…"
                  aria-label="Sign transcription"
                />
                <button
                  className="send-button"
                  style={{ borderRadius: 15 }}
                  aria-label="Send sign transcription and change turn"
                  onPointerDown={beginSendHold}
                  onPointerUp={cancelSendHold}
                  onPointerCancel={cancelSendHold}
                  onPointerLeave={cancelSendHold}
                  onContextMenu={(event) => event.preventDefault()}
                  onClick={handleSendClick}
                >
                  {icons.check}
                </button>
              </div>
            </div>
          )}
        </div>
      </section>

      {endConversationOpen && (
        <>
          <button
            className="sheet-backdrop"
            aria-label="Cancel ending conversation"
            onClick={() => setEndConversationOpen(false)}
          />
          <section
            className="quick-sheet end-conversation-sheet"
            role="alertdialog"
            aria-modal="true"
            aria-labelledby="end-conversation-title"
          >
            <div className="sheet-handle" />
            <div className="end-conversation-icon">{icons.close}</div>
            <h2 id="end-conversation-title">End conversation?</h2>
            <p>This removes all messages and starts a new conversation with your turn.</p>
            <div className="end-conversation-actions">
              <button onClick={() => setEndConversationOpen(false)}>Cancel</button>
              <button className="danger" onClick={endConversation}>
                End conversation
              </button>
            </div>
          </section>
        </>
      )}

      {quickOpen && quickEnabled && turn === "You" && modality === "Text" && (
        <>
          <button
            className="sheet-backdrop"
            aria-label="Close quick statements"
            onClick={() => setQuickOpen(false)}
          />
          <section className="quick-sheet quick-statements-sheet" aria-label="Quick statements">
            <div className="sheet-handle" />
            <div className="quick-statements-sheet-heading">
              <div>
                {currentQuickGroup && (
                  <button
                    className="quick-sheet-back"
                    aria-label="Back to previous group"
                    onClick={() => setQuickMenuPath((path) => path.slice(0, -1))}
                  >
                    {icons.back}
                  </button>
                )}
                <span>
                  {!currentQuickGroup && icons.bolt}
                  <h2>{currentQuickGroup ?? "Quick statements"}</h2>
                </span>
              </div>
              <button
                className="quick-sheet-close"
                aria-label="Close quick statements"
                onClick={() => setQuickOpen(false)}
              >
                {icons.close}
              </button>
            </div>
            <div className="quick-sheet-list">
              {visibleQuickGroups.map((group) => {
                const count =
                  (quickMenuGroups[group]?.length ?? 0) + (quickMenuNested[group]?.length ?? 0);
                return (
                  <button
                    className="quick-sheet-list-item group"
                    key={group}
                    onClick={() => setQuickMenuPath((path) => [...path, group])}
                  >
                    <span>
                      <strong>{group}</strong>
                      <small>
                        {count} {count === 1 ? "item" : "items"}
                      </small>
                    </span>
                    {icons.chevron}
                  </button>
                );
              })}
              {visibleQuickStatements.map((entry) => (
                <button
                  className="quick-sheet-list-item statement"
                  key={`${currentQuickGroup ?? "root"}-${entry.id}`}
                  onClick={() => {
                    setDraft(entry.text);
                    setQuickOpen(false);
                  }}
                >
                  <span>{entry.text}</span>
                </button>
              ))}
              {visibleQuickGroups.length === 0 && visibleQuickStatements.length === 0 && (
                <div className="quick-sheet-empty">
                  <strong>Nothing here yet</strong>
                  <span>Add groups or statements from Quick Statements setup.</span>
                </div>
              )}
            </div>
          </section>
        </>
      )}

      {qrOpen && (
        <>
          <button
            className="sheet-backdrop"
            aria-label="Close invitation"
            onClick={() => setQrOpen(false)}
          />
          <section className="quick-sheet qr-sheet" aria-label="Invite to talk">
            <div className="sheet-handle" />
            <div className="qr-sheet-heading">
              <h2>Connect a Second Device</h2>
              <button
                className="close-button qr-close-button"
                style={{ borderRadius: 14 }}
                onClick={() => setQrOpen(false)}
                aria-label="Close invitation"
              >
                {icons.close}
              </button>
            </div>
            <p
              className="qr-description"
              style={{ width: "100%", maxWidth: "none", textAlign: "left" }}
            >
              Ask the other person to scan this with their phone camera. It opens in their browser,
              no app needed.
            </p>
            <div className="qr-code" aria-label="QR code for the conversation">
              <img src="/brand/conversation-qr.png" alt="Scan to connect a second device" />
            </div>
          </section>
        </>
      )}
    </main>
  );
}

export default App;
