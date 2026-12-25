import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { GameState } from '../model/StoryModels';
import { StoryEngine } from './StoryEngine';

const PREF_NAME: string = 'wugang_archive';
const SAVE_KEY: string = 'case_013_save';

export class ArchiveRepository {
  private context: common.UIAbilityContext;
  private store: preferences.Preferences | null = null;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  private async openStore(): Promise<preferences.Preferences> {
    if (this.store !== null) {
      return this.store;
    }
    const store = await preferences.getPreferences(this.context, { name: PREF_NAME });
    this.store = store;
    return store;
  }

  async load(): Promise<GameState | null> {
    try {
      const store = await this.openStore();
      const raw = await store.get(SAVE_KEY, '') as string;
      if (raw === '') {
        return null;
      }
      return StoryEngine.deserialize(raw);
    } catch (error) {
      return null;
    }
  }

  async save(state: GameState): Promise<void> {
    const store = await this.openStore();
    const payload = StoryEngine.serialize(state);
    await store.put(SAVE_KEY, payload);
    await store.flush();
  }

  async clear(): Promise<void> {
    const store = await this.openStore();
    await store.clear();
    await store.flush();
  }
}
