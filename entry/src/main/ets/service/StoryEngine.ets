import { ChoiceDef, ChoiceResult, ClueDef, EndingDef, GameLogEntry, GameState, SceneDef, StoryNodeDef } from '../model/StoryModels';
import { START_NODE_ID, STORY_CATALOG } from '../data/StoryData';

export class StoryEngine {
  static createInitialState(): GameState {
    const now = Date.now();
    return {
      version: 1,
      currentNodeId: START_NODE_ID,
      clues: [],
      flags: [],
      completedScenes: [],
      visitedNodes: [START_NODE_ID],
      log: [{
        id: 1,
        nodeId: START_NODE_ID,
        title: '雨夜闭馆',
        choice: '开始调查',
        message: '你在旧图书馆的借阅台前醒来。',
        timestamp: now
      }],
      endingId: '',
      updatedAt: now
    };
  }

  static getNode(id: string): StoryNodeDef | undefined {
    return STORY_CATALOG.nodes.find((node: StoryNodeDef) => node.id === id);
  }

  static getScene(id: string): SceneDef | undefined {
    return STORY_CATALOG.scenes.find((scene: SceneDef) => scene.id === id);
  }

  static getClue(id: string): ClueDef | undefined {
    return STORY_CATALOG.clues.find((clue: ClueDef) => clue.id === id);
  }

  static getEnding(id: string): EndingDef | undefined {
    return STORY_CATALOG.endings.find((ending: EndingDef) => ending.id === id);
  }

  static getCurrentNode(state: GameState): StoryNodeDef {
    const node = StoryEngine.getNode(state.currentNodeId);
    return node === undefined ? STORY_CATALOG.nodes[0] : node;
  }

  static getCurrentScene(state: GameState): SceneDef {
    const node = StoryEngine.getCurrentNode(state);
    const scene = StoryEngine.getScene(node.sceneId);
    return scene === undefined ? STORY_CATALOG.scenes[0] : scene;
  }

  static getCurrentEnding(state: GameState): EndingDef | undefined {
    if (state.endingId === '') {
      return undefined;
    }
    return StoryEngine.getEnding(state.endingId);
  }

  static getSceneNodeCount(sceneId: string): number {
    return STORY_CATALOG.nodes.filter((node: StoryNodeDef) => node.sceneId === sceneId).length;
  }

  static getSceneVisitedCount(state: GameState, sceneId: string): number {
    return state.visitedNodes.filter((id: string) => {
      const node = StoryEngine.getNode(id);
      return node !== undefined && node.sceneId === sceneId;
    }).length;
  }

  static getSceneStatus(state: GameState, sceneId: string): string {
    if (state.endingId !== '' || state.completedScenes.includes(sceneId)) {
      return '已完成';
    }
    if (StoryEngine.getCurrentScene(state).id === sceneId) {
      return '调查中';
    }
    return '未解锁';
  }

  static isSceneUnlocked(state: GameState, sceneId: string): boolean {
    const scene = StoryEngine.getScene(sceneId);
    if (scene === undefined) {
      return false;
    }
    if (state.endingId !== '' || scene.index === 1) {
      return true;
    }
    for (const previous of STORY_CATALOG.scenes) {
      if (previous.index < scene.index && !state.completedScenes.includes(previous.id)) {
        return false;
      }
    }
    return true;
  }

  static getProgress(state: GameState): number {
    if (state.endingId !== '') {
      return 100;
    }
    const currentScene = StoryEngine.getCurrentScene(state);
    const total = StoryEngine.getSceneNodeCount(currentScene.id);
    const visited = StoryEngine.getSceneVisitedCount(state, currentScene.id);
    const withinScene = total <= 0 ? 0 : Math.max(0, visited - 1) / total;
    const percent = (state.completedScenes.length + withinScene) / STORY_CATALOG.scenes.length * 100;
    return Math.min(99, Math.max(0, Math.round(percent)));
  }

  static isTrueEndingReady(state: GameState): boolean {
    return state.clues.length >= 5
      && state.clues.includes('lab_record')
      && state.clues.includes('tower_key')
      && state.flags.includes('card_back')
      && state.flags.includes('zhou_statement');
  }

  static getEvidenceStatus(state: GameState): string {
    if (state.endingId !== '') {
      return state.endingId === 'ending_dawn' ? '真相已归档' : '档案仍被封存';
    }
    if (StoryEngine.isTrueEndingReady(state)) {
      return '证据链完整 · 可揭晓真相';
    }
    if (state.clues.length > 0) {
      return '线索继续拼合中';
    }
    return '尚未建立证据链';
  }

  static applyChoice(state: GameState, choiceId: string): ChoiceResult {
    if (state.endingId !== '') {
      return {
        ok: false,
        state: state,
        message: '调查已经结束，请重新开始或读取其他存档。',
        ended: true
      };
    }

    const node = StoryEngine.getNode(state.currentNodeId);
    if (node === undefined) {
      return { ok: false, state: state, message: '当前节点不存在，请读取存档。', ended: false };
    }

    const choice = node.choices.find((item: ChoiceDef) => item.id === choiceId);
    if (choice === undefined) {
      return { ok: false, state: state, message: '这个选择不存在。', ended: false };
    }

    if (choice.requiresClue !== undefined && !state.clues.includes(choice.requiresClue)) {
      const required = StoryEngine.getClue(choice.requiresClue);
      const title = required === undefined ? choice.requiresClue : required.title;
      return { ok: false, state: state, message: `需要线索「${title}」后才能这样调查。`, ended: false };
    }

    const clues = state.clues.slice();
    const flags = state.flags.slice();
    const completed = state.completedScenes.slice();
    const visited = state.visitedNodes.slice();
    const logs = state.log.slice();

    let message = '已记录选择。';
    if (choice.clueId !== undefined && !clues.includes(choice.clueId)) {
      clues.push(choice.clueId);
      const clue = StoryEngine.getClue(choice.clueId);
      message = `获得线索：${clue === undefined ? choice.clueId : clue.title}`;
    }
    if (choice.flag !== undefined && !flags.includes(choice.flag)) {
      flags.push(choice.flag);
    }

    let nextNodeId = choice.nextNodeId;
    let endingId = '';
    if (choice.ending !== undefined) {
      const ready = choice.ending === 'true_if_evidence' && StoryEngine.isTrueEndingReady({
        version: 1,
        currentNodeId: state.currentNodeId,
        clues: clues,
        flags: flags,
        completedScenes: completed,
        visitedNodes: visited,
        log: logs,
        endingId: '',
        updatedAt: Date.now()
      });
      endingId = ready ? 'ending_dawn' : 'ending_fog';
      nextNodeId = state.currentNodeId;
      message = ready ? '结局：晨雾散尽' : '结局：雾锁钟楼';
    }

    if (endingId !== '') {
      nextNodeId = state.currentNodeId;
      for (const scene of STORY_CATALOG.scenes) {
        if (!completed.includes(scene.id)) {
          completed.push(scene.id);
        }
      }
    } else if (nextNodeId !== '') {
      const nextNode = StoryEngine.getNode(nextNodeId);
      if (nextNode !== undefined) {
        if (nextNode.sceneId !== node.sceneId && !completed.includes(node.sceneId)) {
          completed.push(node.sceneId);
        }
        if (!visited.includes(nextNodeId)) {
          visited.push(nextNodeId);
        }
      }
    }

    const nextLog: GameLogEntry = {
      id: logs.length + 1,
      nodeId: node.id,
      title: node.title,
      choice: choice.label,
      message: message,
      timestamp: Date.now()
    };
    logs.push(nextLog);
    const trimmedLogs = logs.length > 40 ? logs.slice(logs.length - 40) : logs;

    const nextState: GameState = {
      version: 1,
      currentNodeId: nextNodeId,
      clues: clues,
      flags: flags,
      completedScenes: completed,
      visitedNodes: visited,
      log: trimmedLogs,
      endingId: endingId,
      updatedAt: Date.now()
    };

    return {
      ok: true,
      state: nextState,
      message: message,
      ended: endingId !== ''
    };
  }

  static serialize(state: GameState): string {
    return JSON.stringify(state);
  }

  static deserialize(json: string): GameState | null {
    if (json === '') {
      return null;
    }
    try {
      const raw = JSON.parse(json) as GameState;
      if (raw === null || raw === undefined || raw.version !== 1) {
        return null;
      }
      if (typeof raw.currentNodeId !== 'string' || StoryEngine.getNode(raw.currentNodeId) === undefined) {
        return null;
      }
      if (!Array.isArray(raw.clues) || !Array.isArray(raw.flags) || !Array.isArray(raw.completedScenes)
        || !Array.isArray(raw.visitedNodes) || !Array.isArray(raw.log)) {
        return null;
      }
      if (typeof raw.endingId !== 'string') {
        return null;
      }
      if (raw.endingId !== '' && StoryEngine.getEnding(raw.endingId) === undefined) {
        return null;
      }
      const clues: string[] = [];
      for (const clueId of raw.clues) {
        if (typeof clueId === 'string' && StoryEngine.getClue(clueId) !== undefined && !clues.includes(clueId)) {
          clues.push(clueId);
        }
      }
      const flags: string[] = [];
      for (const flag of raw.flags) {
        if (typeof flag === 'string' && !flags.includes(flag)) {
          flags.push(flag);
        }
      }
      const completed: string[] = [];
      for (const sceneId of raw.completedScenes) {
        if (typeof sceneId === 'string' && StoryEngine.getScene(sceneId) !== undefined && !completed.includes(sceneId)) {
          completed.push(sceneId);
        }
      }
      const visited: string[] = [];
      for (const nodeId of raw.visitedNodes) {
        if (typeof nodeId === 'string' && StoryEngine.getNode(nodeId) !== undefined && !visited.includes(nodeId)) {
          visited.push(nodeId);
        }
      }
      const logs: GameLogEntry[] = [];
      for (const entry of raw.log) {
        if (entry !== null && entry !== undefined && typeof entry.id === 'number' && typeof entry.nodeId === 'string') {
          logs.push(entry);
        }
      }
      return {
        version: 1,
        currentNodeId: raw.currentNodeId,
        clues: clues,
        flags: flags,
        completedScenes: completed,
        visitedNodes: visited,
        log: logs.length > 40 ? logs.slice(logs.length - 40) : logs,
        endingId: raw.endingId,
        updatedAt: typeof raw.updatedAt === 'number' ? raw.updatedAt : Date.now()
      };
    } catch (error) {
      return null;
    }
  }
}
