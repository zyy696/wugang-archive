import { describe, expect, it } from '@ohos/hypium';
import { STORY_CATALOG } from '../main/ets/data/StoryData';
import { GameState } from '../main/ets/model/StoryModels';
import { StoryEngine } from '../main/ets/service/StoryEngine';

function stateAt(nodeId: string, clues: string[], flags: string[]): GameState {
  return {
    version: 1,
    currentNodeId: nodeId,
    clues: clues,
    flags: flags,
    completedScenes: [],
    visitedNodes: [nodeId],
    log: [],
    endingId: '',
    updatedAt: 1
  };
}

export default function localUnitTest() {
  describe('WuGangArchive.StoryEngine', () => {
    it('catalog_has_required_content', 0, () => {
      expect(STORY_CATALOG.scenes.length).assertEqual(3);
      expect(STORY_CATALOG.nodes.length).assertEqual(12);
      expect(STORY_CATALOG.clues.length).assertEqual(6);
      expect(STORY_CATALOG.endings.length).assertEqual(2);
    });

    it('initial_state_starts_at_rainy_library', 0, () => {
      const state = StoryEngine.createInitialState();
      expect(state.currentNodeId).assertEqual('lib_arrival');
      expect(state.clues.length).assertEqual(0);
      expect(state.visitedNodes.length).assertEqual(1);
      expect(StoryEngine.getCurrentScene(state).id).assertEqual('library');
    });

    it('branch_choice_sets_clue_and_flag', 0, () => {
      let state = StoryEngine.createInitialState();
      let result = StoryEngine.applyChoice(state, 'lib_go_desk');
      expect(result.ok).assertTrue();
      expect(result.state.currentNodeId).assertEqual('lib_desk');
      result = StoryEngine.applyChoice(result.state, 'lib_card_back');
      expect(result.ok).assertTrue();
      expect(result.state.clues.includes('borrow_card')).assertTrue();
      expect(result.state.flags.includes('card_back')).assertTrue();
      expect(result.state.currentNodeId).assertEqual('lib_shelf');
    });

    it('missing_clue_blocks_tower_key_exception', 0, () => {
      const state = stateAt('tower_clock', [], []);
      const result = StoryEngine.applyChoice(state, 'tower_key');
      expect(result.ok).assertFalse();
      expect(result.message).assertContain('旧照片');
      expect(result.state.currentNodeId).assertEqual('tower_clock');
    });

    it('old_photo_unlocks_tower_key_boundary', 0, () => {
      const state = stateAt('tower_clock', ['old_photo'], []);
      const result = StoryEngine.applyChoice(state, 'tower_key');
      expect(result.ok).assertTrue();
      expect(result.state.clues.includes('tower_key')).assertTrue();
      expect(result.state.currentNodeId).assertEqual('tower_zhou');
    });

    it('true_ending_requires_evidence_chain', 0, () => {
      const state = stateAt(
        'tower_final',
        ['borrow_card', 'old_photo', 'lab_record', 'tower_key', 'folded_note'],
        ['card_back', 'zhou_statement']
      );
      const result = StoryEngine.applyChoice(state, 'tower_publish');
      expect(result.ok).assertTrue();
      expect(result.ended).assertTrue();
      expect(result.state.endingId).assertEqual('ending_dawn');
      expect(result.state.completedScenes.length).assertEqual(3);
      expect(StoryEngine.getProgress(result.state)).assertEqual(100);
    });

    it('fog_ending_when_evidence_is_incomplete', 0, () => {
      const state = stateAt(
        'tower_final',
        ['borrow_card', 'old_photo', 'tower_key'],
        ['card_back']
      );
      const result = StoryEngine.applyChoice(state, 'tower_publish');
      expect(result.ok).assertTrue();
      expect(result.state.endingId).assertEqual('ending_fog');
    });

    it('invalid_choice_is_ignored', 0, () => {
      const state = StoryEngine.createInitialState();
      const result = StoryEngine.applyChoice(state, 'not_a_real_choice');
      expect(result.ok).assertFalse();
      expect(result.state).assertEqual(state);
    });

    it('invalid_json_falls_back_to_null_exception', 0, () => {
      const state = StoryEngine.createInitialState();
      const encoded = StoryEngine.serialize(state);
      const decoded = StoryEngine.deserialize(encoded);
      expect(decoded !== null).assertTrue();
      expect(decoded === null ? '' : decoded.currentNodeId).assertEqual('lib_arrival');
      expect(StoryEngine.deserialize('{bad json')).assertEqual(null);
      expect(StoryEngine.deserialize('')).assertEqual(null);
    });
  });
}
