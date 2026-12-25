export type EndingMode = 'true_if_evidence' | 'fog';

export interface ClueDef {
  id: string;
  title: string;
  category: string;
  summary: string;
  detail: string;
  source: string;
  icon: string;
  accent: string;
}

export interface ChoiceDef {
  id: string;
  label: string;
  note: string;
  nextNodeId: string;
  clueId?: string;
  flag?: string;
  requiresClue?: string;
  ending?: EndingMode;
}

export interface StoryNodeDef {
  id: string;
  sceneId: string;
  title: string;
  kicker: string;
  body: string;
  choices: ChoiceDef[];
}

export interface SceneDef {
  id: string;
  index: number;
  chapter: string;
  title: string;
  subtitle: string;
  description: string;
  image: string;
  accent: string;
}

export interface EndingDef {
  id: string;
  title: string;
  tagline: string;
  body: string;
  isTrue: boolean;
  accent: string;
}

export interface StoryCatalog {
  scenes: SceneDef[];
  clues: ClueDef[];
  nodes: StoryNodeDef[];
  endings: EndingDef[];
}

export interface GameLogEntry {
  id: number;
  nodeId: string;
  title: string;
  choice: string;
  message: string;
  timestamp: number;
}

export interface GameState {
  version: number;
  currentNodeId: string;
  clues: string[];
  flags: string[];
  completedScenes: string[];
  visitedNodes: string[];
  log: GameLogEntry[];
  endingId: string;
  updatedAt: number;
}

export interface ChoiceResult {
  ok: boolean;
  state: GameState;
  message: string;
  ended: boolean;
}
