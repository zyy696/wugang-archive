import { common } from '@kit.AbilityKit';
import { ArchiveRepository } from '../service/ArchiveRepository';
import { StoryEngine } from '../service/StoryEngine';
import { STORY_CATALOG } from '../data/StoryData';
import {
  ChoiceDef,
  ClueDef,
  EndingDef,
  GameLogEntry,
  GameState,
  SceneDef,
  StoryNodeDef
} from '../model/StoryModels';

const C_BG: string = '#050A14';
const C_PANEL: string = '#0B1422';
const C_PANEL_2: string = '#101E31';
const C_BORDER: string = '#22364B';
const C_GOLD: string = '#D6A85C';
const C_TEAL: string = '#57C8C0';
const C_TEXT: string = '#F5EDD8';
const C_MUTED: string = '#91A5B8';
const C_SUBTLE: string = '#5F7488';
const C_RED: string = '#E27777';

@Entry
@Component
struct Index {
  @State state: GameState = StoryEngine.createInitialState();
  @State activeTab: number = 0;
  @State ready: boolean = false;
  @State showStory: boolean = false;
  @State showEnding: boolean = false;
  @State showResetConfirm: boolean = false;
  @State selectedClueId: string = '';
  @State notice: string = '';
  @State saveStatus: string = '等待存档';
  private repo: ArchiveRepository | null = null;
  private readonly scenes: SceneDef[] = STORY_CATALOG.scenes;
  private readonly clues: ClueDef[] = STORY_CATALOG.clues;

  aboutToAppear(): void {
    this.repo = new ArchiveRepository(getContext(this) as common.UIAbilityContext);
    this.restore();
  }

  private async restore(): Promise<void> {
    const repo = this.repo;
    if (repo === null) {
      this.ready = true;
      return;
    }
    try {
      const loaded = await repo.load();
      if (loaded !== null) {
        this.state = loaded;
        this.saveStatus = '已恢复上次存档';
        if (loaded.endingId !== '') {
          this.showEnding = true;
        }
      } else {
        this.saveStatus = '尚无存档';
      }
    } catch (error) {
      this.saveStatus = '读取失败';
    } finally {
      this.ready = true;
    }
  }

  private async saveCurrent(): Promise<void> {
    const repo = this.repo;
    if (repo === null) {
      return;
    }
    try {
      await repo.save(this.state);
      this.saveStatus = '已自动保存';
    } catch (error) {
      this.saveStatus = '保存失败';
    }
  }

  private async choose(choiceId: string): Promise<void> {
    const result = StoryEngine.applyChoice(this.state, choiceId);
    if (!result.ok) {
      this.notice = result.message;
      return;
    }
    this.state = result.state;
    this.notice = result.message;
    await this.saveCurrent();
    if (result.ended) {
      this.showStory = false;
      this.showEnding = true;
    }
  }

  private async saveNow(): Promise<void> {
    if (this.repo === null) {
      this.notice = '存档尚未准备好。';
      return;
    }
    try {
      await this.repo.save(this.state);
      this.saveStatus = '手动保存完成';
      this.notice = '调查进度已写入本地存档。';
    } catch (error) {
      this.saveStatus = '保存失败';
      this.notice = '写入存档失败，请稍后再试。';
    }
  }

  private async loadNow(): Promise<void> {
    const repo = this.repo;
    if (repo === null) {
      return;
    }
    try {
      const loaded = await repo.load();
      if (loaded === null) {
        this.notice = '没有找到可读取的存档。';
        return;
      }
      this.state = loaded;
      this.showStory = false;
      this.showEnding = loaded.endingId !== '';
      this.selectedClueId = '';
      this.activeTab = 0;
      this.saveStatus = '已读取存档';
      this.notice = '已恢复最近的调查进度。';
    } catch (error) {
      this.notice = '读取存档失败，请稍后再试。';
    }
  }

  private async resetGame(): Promise<void> {
    this.showResetConfirm = false;
    this.showStory = false;
    this.showEnding = false;
    this.selectedClueId = '';
    this.activeTab = 0;
    this.notice = '';
    const fresh = StoryEngine.createInitialState();
    this.state = fresh;
    this.saveStatus = '已重新开始';
    const repo = this.repo;
    if (repo !== null) {
      try {
        await repo.clear();
        await repo.save(fresh);
      } catch (error) {
        this.saveStatus = '重置后保存失败';
      }
    }
  }

  private currentNode(): StoryNodeDef {
    return StoryEngine.getCurrentNode(this.state);
  }

  private currentScene(): SceneDef {
    return StoryEngine.getCurrentScene(this.state);
  }

  private ending(): EndingDef | undefined {
    return StoryEngine.getCurrentEnding(this.state);
  }

  private currentProgress(): number {
    return StoryEngine.getProgress(this.state);
  }

  private isClueFound(id: string): boolean {
    return this.state.clues.includes(id);
  }

  private clueById(id: string): ClueDef | undefined {
    return StoryEngine.getClue(id);
  }

  private isChoiceAvailable(choice: ChoiceDef): boolean {
    return choice.requiresClue === undefined || this.state.clues.includes(choice.requiresClue);
  }

  private choiceNote(choice: ChoiceDef): string {
    if (choice.requiresClue !== undefined && !this.state.clues.includes(choice.requiresClue)) {
      const clue = StoryEngine.getClue(choice.requiresClue);
      return `需要线索：${clue === undefined ? '未知线索' : clue.title}`;
    }
    return choice.note;
  }

  private sceneResource(image: string): Resource {
    if (image === 'scene_lab') {
      return $r('app.media.scene_lab');
    }
    if (image === 'scene_tower') {
      return $r('app.media.scene_tower');
    }
    return $r('app.media.scene_lib');
  }

  private recentLogs(): GameLogEntry[] {
    return this.state.log.slice().reverse();
  }

  private formatTime(timestamp: number): string {
    const d = new Date(timestamp);
    const h = d.getHours();
    const m = d.getMinutes();
    const hh = h < 10 ? `0${h}` : `${h}`;
    const mm = m < 10 ? `0${m}` : `${m}`;
    return `${hh}:${mm}`;
  }

  private openScene(scene: SceneDef): void {
    if (!StoryEngine.isSceneUnlocked(this.state, scene.id)) {
      this.notice = '先完成上一幕调查。';
      return;
    }
    if (this.state.endingId !== '') {
      this.showEnding = true;
      return;
    }
    if (this.currentScene().id === scene.id) {
      this.notice = '';
      this.showStory = true;
      return;
    }
    this.activeTab = 1;
    this.notice = '本幕已经完成，可以在线索板回顾证据。';
  }

  private openClue(id: string): void {
    if (this.isClueFound(id)) {
      this.selectedClueId = id;
    } else {
      this.notice = '这条线索还没有被发现。';
      this.activeTab = 1;
    }
  }

  private closeStory(): void {
    this.showStory = false;
    this.notice = '';
  }

  private closeEnding(): void {
    this.showEnding = false;
    this.activeTab = 2;
  }

  private requestReset(): void {
    this.showResetConfirm = true;
  }

  private statusColor(status: string): string {
    if (status === '已完成') {
      return C_TEAL;
    }
    if (status === '调查中') {
      return C_GOLD;
    }
    return C_SUBTLE;
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Image($r('app.media.night_bg'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(0.75)

      Column() {
        this.header()
        if (this.activeTab === 0) {
          this.exploreView()
        } else if (this.activeTab === 1) {
          this.clueBoardView()
        } else {
          this.archiveView()
        }
        this.bottomNav()
      }
      .width('100%')
      .height('100%')
      .padding({ top: 12 })

      if (this.showStory) {
        this.storyView()
      }
      if (this.showEnding) {
        this.endingView()
      }
      if (this.selectedClueId !== '') {
        this.clueDetailView()
      }
      if (this.showResetConfirm) {
        this.resetConfirmView()
      }
      if (!this.ready) {
        this.loadingView()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C_BG)
  }

  @Builder
  header() {
    Row() {
      Column({ space: 2 }) {
        Text('雾港档案')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
          .letterSpacing(2)
        Text('WUGANG ARCHIVE  ·  CASE 013')
          .fontSize(9)
          .fontColor(C_GOLD)
          .letterSpacing(1.2)
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      Column({ space: 3 }) {
        Text(`线索 ${this.state.clues.length}/6`)
          .fontSize(11)
          .fontColor(C_GOLD)
        Text(`场景 ${this.state.completedScenes.length}/3`)
          .fontSize(10)
          .fontColor(C_MUTED)
      }
      .alignItems(HorizontalAlign.End)
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 8, bottom: 10 })
  }

  @Builder
  exploreView() {
    Scroll() {
      Column({ space: 14 }) {
        this.heroCard()
        this.progressCard()
        this.statusCard()
        ForEach(this.scenes, (scene: SceneDef) => {
          this.sceneCard(scene)
        }, (scene: SceneDef) => scene.id)
        if (this.state.endingId !== '') {
          this.endingShortcut()
        }
        Text('每一次选择都会改变下一幕的可调查内容。')
          .fontSize(11)
          .fontColor(C_SUBTLE)
          .width('100%')
          .textAlign(TextAlign.Center)
          .margin({ top: 2, bottom: 18 })
      }
      .padding({ left: 18, right: 18, top: 2 })
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }

  @Builder
  heroCard() {
    Stack({ alignContent: Alignment.BottomStart }) {
      Image(this.sceneResource(this.currentScene().image))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
      Row()
        .width('100%')
        .height('100%')
        .backgroundColor('#99050A14')
      Column({ space: 5 }) {
        Text(`第 ${this.currentScene().index} 幕 / ${this.currentScene().chapter}`)
          .fontSize(11)
          .fontColor(C_GOLD)
          .letterSpacing(1)
        Text(this.currentScene().title)
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
        Text(this.currentScene().subtitle)
          .fontSize(12)
          .fontColor(C_MUTED)
        Text(StoryEngine.getEvidenceStatus(this.state))
          .fontSize(11)
          .fontColor(this.state.endingId === '' ? C_TEAL : C_GOLD)
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 18, right: 18, bottom: 16 })
    }
    .width('100%')
    .height(178)
    .borderRadius(22)
    .clip(true)
    .border({ width: 1, color: '#33495E' })
  }

  @Builder
  progressCard() {
    Column({ space: 10 }) {
      Row() {
        Text('调查进度')
          .fontSize(12)
          .fontColor(C_MUTED)
        Blank()
        Text(`${this.currentProgress()}%`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_GOLD)
      }
      .width('100%')
      Row() {
        Row()
          .width(`${this.currentProgress()}%`)
          .height(6)
          .backgroundColor(C_GOLD)
          .borderRadius(3)
          .animation({ duration: 450, curve: Curve.EaseOut })
      }
      .width('100%')
      .height(6)
      .backgroundColor('#1B2C3F')
      .borderRadius(3)
      Row() {
        Text(`已发现 ${this.state.clues.length}/6 条线索`)
          .fontSize(10)
          .fontColor(C_MUTED)
        Blank()
        Text(`节点 ${this.state.visitedNodes.length}/12`)
          .fontSize(10)
          .fontColor(C_MUTED)
      }
      .width('100%')
    }
    .width('100%')
    .padding(14)
    .backgroundColor(C_PANEL)
    .borderRadius(18)
    .border({ width: 1, color: C_BORDER })
  }

  @Builder
  statusCard() {
    Column({ space: 10 }) {
      Row() {
        Text('关键状态')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
        Blank()
        Text(StoryEngine.getEvidenceStatus(this.state))
          .fontSize(10)
          .fontColor(this.state.endingId === '' ? C_TEAL : C_GOLD)
      }
      .width('100%')
      Row() {
        this.statBox('线索', `${this.state.clues.length} / 6`, C_GOLD)
        this.statBox('场景', `${this.state.completedScenes.length} / 3`, C_TEAL)
        Column({ space: 4 }) {
          Text(`${this.state.visitedNodes.length}`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_TEXT)
          Text('节点')
            .fontSize(10)
            .fontColor(C_MUTED)
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
    }
    .width('100%')
    .padding(14)
    .backgroundColor(C_PANEL)
    .borderRadius(18)
    .border({ width: 1, color: C_BORDER })
  }

  @Builder
  statBox(label: string, value: string, color: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
      Text(label)
        .fontSize(10)
        .fontColor(C_MUTED)
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  sceneCard(scene: SceneDef) {
    Stack({ alignContent: Alignment.BottomStart }) {
      Image(this.sceneResource(scene.image))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(this.isSceneUnlockedForView(scene) ? 0.8 : 0.28)
      Row()
        .width('100%')
        .height('100%')
        .backgroundColor('#B0050A14')
      Column({ space: 4 }) {
        Row() {
          Text(scene.chapter)
            .fontSize(11)
            .fontColor(scene.accent)
            .letterSpacing(1)
          Blank()
          Text(this.sceneStatusText(scene))
            .fontSize(10)
            .fontColor(this.sceneStatusColor(scene))
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .backgroundColor('#66050A14')
            .borderRadius(9)
        }
        Text(scene.title)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.isSceneUnlockedForView(scene) ? C_TEXT : C_SUBTLE)
        Text(scene.description)
          .fontSize(10)
          .fontColor(this.isSceneUnlockedForView(scene) ? C_MUTED : C_SUBTLE)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .padding({ left: 15, right: 15, bottom: 13 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height(118)
    .borderRadius(18)
    .clip(true)
    .opacity(this.isSceneUnlockedForView(scene) ? 1 : 0.8)
    .border({
      width: 1,
      color: this.currentScene().id === scene.id ? C_GOLD : '#2B4156'
    })
    .onClick(() => {
      this.openScene(scene);
    })
  }

  private isSceneUnlockedForView(scene: SceneDef): boolean {
    return StoryEngine.isSceneUnlocked(this.state, scene.id);
  }

  private sceneStatusText(scene: SceneDef): string {
    return StoryEngine.getSceneStatus(this.state, scene.id);
  }

  private sceneStatusColor(scene: SceneDef): string {
    return this.statusColor(this.sceneStatusText(scene));
  }

  @Builder
  endingShortcut() {
    Row() {
      Column({ space: 4 }) {
        Text('已抵达结局')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_GOLD)
        Text('可以查看档案，或重新开始调查另一条路径。')
          .fontSize(10)
          .fontColor(C_MUTED)
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      Text('查看')
        .fontSize(12)
        .fontColor(C_BG)
        .padding({ left: 12, right: 12, top: 7, bottom: 7 })
        .backgroundColor(C_GOLD)
        .borderRadius(13)
        .onClick(() => {
          this.showEnding = true;
        })
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#171F2C')
    .borderRadius(16)
    .border({ width: 1, color: '#5D4B2D' })
  }

  @Builder
  clueBoardView() {
    Scroll() {
      Column({ space: 13 }) {
        Row() {
          Column({ space: 3 }) {
            Text('线索板')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor(C_TEXT)
            Text('每一条线索都对应一次选择或一次场景调查。')
              .fontSize(11)
              .fontColor(C_MUTED)
          }
          .alignItems(HorizontalAlign.Start)
          Blank()
          Text(`${this.state.clues.length}/6`)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_GOLD)
        }
        .width('100%')
        .padding({ left: 2, right: 2, top: 4, bottom: 2 })

        this.evidenceCard()

        ForEach(this.clues, (clue: ClueDef) => {
          this.clueRow(clue)
        }, (clue: ClueDef) => clue.id)

        Text('未发现的线索会显示为封存卡片；回到场景做出不同选择。')
          .fontSize(10)
          .fontColor(C_SUBTLE)
          .width('100%')
          .textAlign(TextAlign.Center)
          .margin({ top: 4, bottom: 18 })
      }
      .padding({ left: 18, right: 18, top: 2 })
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  @Builder
  evidenceCard() {
    Column({ space: 9 }) {
      Row() {
        Text('证据链')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
        Blank()
        Text(StoryEngine.getEvidenceStatus(this.state))
          .fontSize(10)
          .fontColor(StoryEngine.isTrueEndingReady(this.state) ? C_GOLD : C_TEAL)
      }
      .width('100%')
      Row({ space: 6 }) {
        ForEach(this.clues, (clue: ClueDef) => {
          Row()
            .layoutWeight(1)
            .height(8)
            .borderRadius(4)
            .backgroundColor(this.isClueFound(clue.id) ? clue.accent : '#243447')
        }, (clue: ClueDef) => clue.id)
      }
      .width('100%')
      Text('要公开档案，需要至少 5 条线索，并握住实验记录、钟楼钥匙和两处关键证词。')
        .fontSize(10)
        .fontColor(C_MUTED)
        .lineHeight(17)
    }
    .width('100%')
    .padding(14)
    .backgroundColor(C_PANEL)
    .borderRadius(18)
    .border({ width: 1, color: C_BORDER })
  }

  @Builder
  clueRow(clue: ClueDef) {
    Row({ space: 12 }) {
      Text(this.isClueFound(clue.id) ? clue.icon : '?')
        .fontSize(22)
        .fontColor(this.isClueFound(clue.id) ? clue.accent : C_SUBTLE)
        .width(42)
        .height(42)
        .textAlign(TextAlign.Center)
        .backgroundColor('#111F30')
        .borderRadius(13)
      Column({ space: 4 }) {
        Row({ space: 6 }) {
          Text(this.isClueFound(clue.id) ? clue.category : '封存中')
            .fontSize(9)
            .fontColor(this.isClueFound(clue.id) ? clue.accent : C_SUBTLE)
            .letterSpacing(0.7)
          Text(this.isClueFound(clue.id) ? '已发现' : '未发现')
            .fontSize(9)
            .fontColor(this.isClueFound(clue.id) ? C_TEAL : C_SUBTLE)
        }
        Text(this.isClueFound(clue.id) ? clue.title : '未发现的线索')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.isClueFound(clue.id) ? C_TEXT : C_SUBTLE)
        Text(this.isClueFound(clue.id) ? clue.summary : '在场景中换一种选择，也许会发现新的物证。')
          .fontSize(10)
          .fontColor(this.isClueFound(clue.id) ? C_MUTED : C_SUBTLE)
          .lineHeight(17)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(13)
    .backgroundColor(C_PANEL)
    .borderRadius(18)
    .border({ width: 1, color: this.isClueFound(clue.id) ? '#3A4B5C' : '#18283A' })
    .opacity(this.isClueFound(clue.id) ? 1 : 0.66)
    .onClick(() => {
      this.openClue(clue.id);
    })
  }

  @Builder
  archiveView() {
    Scroll() {
      Column({ space: 14 }) {
        Row() {
          Column({ space: 3 }) {
            Text('档案室')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor(C_TEXT)
            Text('CASE 013  ·  所有进度自动写入本地')
              .fontSize(10)
              .fontColor(C_GOLD)
              .letterSpacing(0.6)
          }
          .alignItems(HorizontalAlign.Start)
          Blank()
          Text(this.state.endingId === '' ? '调查中' : '已结案')
            .fontSize(11)
            .fontColor(this.state.endingId === '' ? C_TEAL : C_GOLD)
            .padding({ left: 10, right: 10, top: 5, bottom: 5 })
            .backgroundColor('#132235')
            .borderRadius(14)
        }
        .width('100%')

        this.archiveSummary()
        this.noticeLine()
        this.logCard()
        this.archiveActions()
        Text('重新开始会清空当前线索、节点和结局记录。')
          .fontSize(10)
          .fontColor(C_SUBTLE)
          .width('100%')
          .textAlign(TextAlign.Center)
          .margin({ bottom: 20 })
      }
      .padding({ left: 18, right: 18, top: 2 })
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  @Builder
  archiveSummary() {
    Column({ space: 12 }) {
      Row() {
        Text('档案摘要')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
        Blank()
        Text(`最后保存 ${this.formatTime(this.state.updatedAt)}`)
          .fontSize(10)
          .fontColor(C_MUTED)
      }
      .width('100%')
      Row() {
        this.archiveField('当前场景', this.currentScene().title)
        this.archiveField('调查进度', `${this.currentProgress()}%`)
      }
      .width('100%')
      Row() {
        this.archiveField('线索数量', `${this.state.clues.length} / 6`)
        this.archiveField('场景完成', `${this.state.completedScenes.length} / 3`)
      }
      .width('100%')
      Row() {
        this.archiveField('证据状态', StoryEngine.getEvidenceStatus(this.state))
        this.archiveField('存档状态', this.saveStatus)
      }
      .width('100%')
    }
    .width('100%')
    .padding(15)
    .backgroundColor(C_PANEL)
    .borderRadius(18)
    .border({ width: 1, color: C_BORDER })
  }

  @Builder
  archiveField(label: string, value: string) {
    Column({ space: 4 }) {
      Text(label)
        .fontSize(9)
        .fontColor(C_SUBTLE)
      Text(value)
        .fontSize(12)
        .fontColor(C_TEXT)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  noticeLine() {
    if (this.notice !== '') {
      Text(this.notice)
        .fontSize(11)
        .fontColor(C_GOLD)
        .width('100%')
        .padding(11)
        .backgroundColor('#182333')
        .borderRadius(13)
        .border({ width: 1, color: '#3B4C5F' })
    }
  }

  @Builder
  logCard() {
    Column({ space: 9 }) {
      Row() {
        Text('调查笔记')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
        Blank()
        Text(`${this.state.log.length} 条`)
          .fontSize(10)
          .fontColor(C_MUTED)
      }
      .width('100%')
      ForEach(this.recentLogs().slice(0, 8), (entry: GameLogEntry) => {
        Row({ space: 9 }) {
          Text(this.formatTime(entry.timestamp))
            .fontSize(9)
            .fontColor(C_GOLD)
            .width(36)
          Column({ space: 2 }) {
            Text(entry.title)
              .fontSize(11)
              .fontColor(C_TEXT)
            Text(entry.choice)
              .fontSize(10)
              .fontColor(C_MUTED)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
      }, (entry: GameLogEntry) => `${entry.id}`)
    }
    .width('100%')
    .padding(15)
    .backgroundColor(C_PANEL)
    .borderRadius(18)
    .border({ width: 1, color: C_BORDER })
  }

  @Builder
  archiveActions() {
    Column({ space: 10 }) {
      Button('保存当前进度')
        .width('100%')
        .height(46)
        .fontSize(14)
        .fontColor(C_BG)
        .backgroundColor(C_GOLD)
        .borderRadius(15)
        .onClick(() => {
          this.saveNow();
        })
      Row({ space: 10 }) {
        Button('读取存档')
          .layoutWeight(1)
          .height(44)
          .fontSize(13)
          .fontColor(C_TEXT)
          .backgroundColor('#142235')
          .borderRadius(14)
          .border({ width: 1, color: C_BORDER })
          .onClick(() => {
            this.loadNow();
          })
        Button('重新开始')
          .layoutWeight(1)
          .height(44)
          .fontSize(13)
          .fontColor(C_RED)
          .backgroundColor('#1B1620')
          .borderRadius(14)
          .border({ width: 1, color: '#55343C' })
          .onClick(() => {
            this.requestReset();
          })
      }
      .width('100%')
    }
    .width('100%')
  }

  @Builder
  bottomNav() {
    Row() {
      this.navItem('探案', '✦', 0)
      this.navItem('线索', '◇', 1)
      this.navItem('档案', '▤', 2)
    }
    .width('100%')
    .height(68)
    .padding({ left: 16, right: 16, bottom: 8 })
    .backgroundColor('#E60A111E')
  }

  @Builder
  navItem(label: string, icon: string, index: number) {
    Column({ space: 3 }) {
      Text(icon)
        .fontSize(18)
        .fontColor(this.activeTab === index ? C_GOLD : C_SUBTLE)
      Text(label)
        .fontSize(10)
        .fontColor(this.activeTab === index ? C_GOLD : C_SUBTLE)
    }
    .layoutWeight(1)
    .height(50)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.activeTab = index;
      this.notice = '';
    })
  }

  @Builder
  storyView() {
    Stack({ alignContent: Alignment.TopStart }) {
      Image($r('app.media.night_bg'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(0.55)
      Column() {
        Row() {
          Text('← 回到档案')
            .fontSize(12)
            .fontColor(C_GOLD)
            .padding({ left: 2, right: 2, top: 8, bottom: 8 })
            .onClick(() => {
              this.closeStory();
            })
          Blank()
          Text(this.currentScene().subtitle)
            .fontSize(10)
            .fontColor(C_MUTED)
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 10, bottom: 6 })

        Scroll() {
          Column({ space: 16 }) {
            Text(this.currentNode().kicker)
              .fontSize(11)
              .fontColor(C_GOLD)
              .letterSpacing(1.2)
              .width('100%')
            Text(this.currentNode().title)
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor(C_TEXT)
              .width('100%')
            if (this.notice !== '') {
              Text(this.notice)
                .fontSize(12)
                .fontColor(C_TEAL)
                .width('100%')
                .padding(12)
                .backgroundColor('#102C2D')
                .borderRadius(13)
                .border({ width: 1, color: '#28595B' })
            }
            Text(this.currentNode().body)
              .fontSize(16)
              .fontColor('#DCE6EE')
              .lineHeight(28)
              .width('100%')
            Text('你的选择')
              .fontSize(11)
              .fontColor(C_GOLD)
              .letterSpacing(1)
              .width('100%')
              .margin({ top: 4 })
            ForEach(this.currentNode().choices, (choice: ChoiceDef) => {
              this.choiceCard(choice)
            }, (choice: ChoiceDef) => choice.id)
            Text(`节点 ${this.state.visitedNodes.length}/12  ·  线索 ${this.state.clues.length}/6`)
              .fontSize(10)
              .fontColor(C_SUBTLE)
              .width('100%')
              .textAlign(TextAlign.Center)
              .margin({ top: 6, bottom: 24 })
          }
          .padding({ left: 22, right: 22, top: 10 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C_BG)
  }

  @Builder
  choiceCard(choice: ChoiceDef) {
    Row({ space: 10 }) {
      Column({ space: 5 }) {
        Text(choice.label)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.isChoiceAvailable(choice) ? C_TEXT : C_SUBTLE)
        Text(this.choiceNote(choice))
          .fontSize(10)
          .fontColor(this.isChoiceAvailable(choice) ? C_MUTED : C_GOLD)
          .lineHeight(17)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Text('→')
        .fontSize(20)
        .fontColor(this.isChoiceAvailable(choice) ? C_GOLD : C_SUBTLE)
    }
    .width('100%')
    .padding(15)
    .backgroundColor(this.isChoiceAvailable(choice) ? '#111F31' : '#0A111D')
    .borderRadius(16)
    .border({ width: 1, color: this.isChoiceAvailable(choice) ? '#36516A' : '#1C2A3A' })
    .opacity(this.isChoiceAvailable(choice) ? 1 : 0.72)
    .onClick(() => {
      this.choose(choice.id);
    })
  }

  @Builder
  clueDetailView() {
    Stack({ alignContent: Alignment.Center }) {
      Row()
        .width('100%')
        .height('100%')
        .backgroundColor('#D9050A14')
        .onClick(() => {
          this.selectedClueId = '';
        })
      Column({ space: 12 }) {
        Row() {
          Text(this.clueById(this.selectedClueId) === undefined ? '?' : this.clueById(this.selectedClueId)!.icon)
            .fontSize(30)
            .fontColor(this.clueById(this.selectedClueId) === undefined ? C_GOLD : this.clueById(this.selectedClueId)!.accent)
          Blank()
          Text('关闭')
            .fontSize(12)
            .fontColor(C_GOLD)
            .onClick(() => {
              this.selectedClueId = '';
            })
        }
        .width('100%')
        Text(this.clueById(this.selectedClueId) === undefined ? '线索' : this.clueById(this.selectedClueId)!.category)
          .fontSize(10)
          .fontColor(C_SUBTLE)
          .letterSpacing(1)
          .width('100%')
        Text(this.clueById(this.selectedClueId) === undefined ? '未发现' : this.clueById(this.selectedClueId)!.title)
          .fontSize(23)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
          .width('100%')
        Text(this.clueById(this.selectedClueId) === undefined ? '' : this.clueById(this.selectedClueId)!.detail)
          .fontSize(14)
          .fontColor('#D5E0E9')
          .lineHeight(25)
          .width('100%')
        Text(this.clueById(this.selectedClueId) === undefined ? '' : `发现地点：${this.clueById(this.selectedClueId)!.source}`)
          .fontSize(10)
          .fontColor(C_GOLD)
          .width('100%')
      }
      .width('86%')
      .padding(20)
      .backgroundColor('#0E1A2A')
      .borderRadius(22)
      .border({ width: 1, color: '#4C3F2C' })
      .shadow({ radius: 28, color: '#B0000000', offsetX: 0, offsetY: 10 })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  endingView() {
    Stack({ alignContent: Alignment.TopStart }) {
      Image($r('app.media.night_bg'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(0.65)
      Column({ space: 18 }) {
        Text('CASE 013  /  ENDING')
          .fontSize(11)
          .fontColor(C_GOLD)
          .letterSpacing(1.4)
          .width('100%')
        Text(this.ending() === undefined ? '档案' : this.ending()!.title)
          .fontSize(36)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.ending() !== undefined && this.ending()!.isTrue ? C_GOLD : C_TEXT)
          .width('100%')
        Text(this.ending() === undefined ? '' : this.ending()!.tagline)
          .fontSize(14)
          .fontColor(this.ending() !== undefined && this.ending()!.isTrue ? C_GOLD : C_MUTED)
          .width('100%')
        Divider().color('#3C4C5D').margin({ top: 2, bottom: 2 })
        Text(this.ending() === undefined ? '' : this.ending()!.body)
          .fontSize(16)
          .fontColor('#DCE6EE')
          .lineHeight(29)
          .width('100%')
        Row() {
          Text('线索')
            .fontSize(11)
            .fontColor(C_SUBTLE)
          Text(` ${this.state.clues.length}/6`)
            .fontSize(16)
            .fontColor(C_GOLD)
          Blank()
          Text('调查笔记')
            .fontSize(11)
            .fontColor(C_SUBTLE)
          Text(` ${this.state.log.length} 条`)
            .fontSize(16)
            .fontColor(C_GOLD)
        }
        .width('100%')
        .padding({ top: 12, bottom: 12 })
        .border({ width: { top: 1, bottom: 1 }, color: '#2B3B4C' })
        Button('回到档案')
          .width('100%')
          .height(48)
          .fontSize(14)
          .fontColor(C_BG)
          .backgroundColor(C_GOLD)
          .borderRadius(15)
          .onClick(() => {
            this.closeEnding();
          })
        Button('重新开始调查')
          .width('100%')
          .height(44)
          .fontSize(13)
          .fontColor(C_TEXT)
          .backgroundColor('#142235')
          .borderRadius(15)
          .border({ width: 1, color: C_BORDER })
          .onClick(() => {
            this.showEnding = false;
            this.showResetConfirm = true;
          })
      }
      .padding({ left: 24, right: 24, top: 42 })
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C_BG)
  }

  @Builder
  resetConfirmView() {
    Stack({ alignContent: Alignment.Center }) {
      Row()
        .width('100%')
        .height('100%')
        .backgroundColor('#D9050A14')
      Column({ space: 14 }) {
        Text('重新开始调查？')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
          .width('100%')
        Text('当前线索、节点和结局记录将被清空。已有的本地存档也会被新的调查覆盖。')
          .fontSize(13)
          .fontColor(C_MUTED)
          .lineHeight(22)
          .width('100%')
        Row({ space: 10 }) {
          Button('取消')
            .layoutWeight(1)
            .height(42)
            .fontSize(13)
            .fontColor(C_TEXT)
            .backgroundColor('#142235')
            .borderRadius(13)
            .onClick(() => {
              this.showResetConfirm = false;
            })
          Button('确认重开')
            .layoutWeight(1)
            .height(42)
            .fontSize(13)
            .fontColor(C_BG)
            .backgroundColor(C_GOLD)
            .borderRadius(13)
            .onClick(() => {
              this.resetGame();
            })
        }
        .width('100%')
      }
      .width('84%')
      .padding(20)
      .backgroundColor('#0E1A2A')
      .borderRadius(22)
      .border({ width: 1, color: '#4C3F2C' })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  loadingView() {
    Stack({ alignContent: Alignment.Center }) {
      Row()
        .width('100%')
        .height('100%')
        .backgroundColor(C_BG)
      Column({ space: 14 }) {
        LoadingProgress()
          .width(38)
          .height(38)
          .color(C_GOLD)
        Text('正在翻开 013 号档案……')
          .fontSize(13)
          .fontColor(C_MUTED)
      }
    }
    .width('100%')
    .height('100%')
  }
}


