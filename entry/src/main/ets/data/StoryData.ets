import { ClueDef, EndingDef, SceneDef, StoryCatalog, StoryNodeDef } from '../model/StoryModels';

export const START_NODE_ID: string = 'lib_arrival';

const SCENES: SceneDef[] = [
  {
    id: 'library',
    index: 1,
    chapter: '01',
    title: '旧图书馆',
    subtitle: '雨夜 · 闭馆之后',
    description: '借阅台、靠窗书架、一张 1998 年的借阅卡。',
    image: 'scene_lib',
    accent: '#57C8C0'
  },
  {
    id: 'lab',
    index: 2,
    chapter: '02',
    title: '实验楼',
    subtitle: '地下档案室 · 门禁之外',
    description: '门禁登记、铁盒旧照、周予的证词。',
    image: 'scene_lab',
    accent: '#7DA7FF'
  },
  {
    id: 'tower',
    index: 3,
    chapter: '03',
    title: '钟楼',
    subtitle: '顶层 · 第十三声',
    description: '停摆的钟、钟摆后的黄铜片、最后一页档案。',
    image: 'scene_tower',
    accent: '#D6A85C'
  }
];

const CLUES: ClueDef[] = [
  {
    id: 'borrow_card',
    title: '1998 年借阅卡',
    category: '借阅记录',
    summary: '姓名林见秋，年份 1998，背面有一行被擦过的铅笔字。',
    detail: '卡面姓名是林见秋，借阅日期 1998-10-13；背面有一行被擦过的铅笔字：“还书日不是 1998，是 2026”。卡套内侧的编号与旧档案室铁盒编号一致。',
    source: '旧图书馆 · 借阅台',
    icon: '▣',
    accent: '#D6A85C'
  },
  {
    id: 'folded_note',
    title: '折角便签',
    category: '现场物证',
    summary: '“钟楼多响一声的那晚，档案室有人。”',
    detail: '便签从一本 1998 年的校刊里掉出，折角处写着：“钟楼多响一声的那晚，档案室有人。”字迹与借阅卡背面的铅笔字相近。',
    source: '旧图书馆 · 靠窗书架',
    icon: '▤',
    accent: '#57C8C0'
  },
  {
    id: 'access_log',
    title: '门禁登记',
    category: '时间线',
    summary: '1998-10-13 23:47，地下档案室有两次相同临时卡记录。',
    detail: '登记簿显示，1998-10-13 23:47 同一张临时卡在地下档案室刷了两次；持卡人签名一栏被撕掉，只剩一个“林”字。',
    source: '实验楼 · 门禁处',
    icon: '▦',
    accent: '#7DA7FF'
  },
  {
    id: 'old_photo',
    title: '旧照片',
    category: '影像',
    summary: '林见秋站在钟楼前，钟面停在 23:47。',
    detail: '照片摄于 1998 年 10 月，林见秋站在钟楼前，身后的钟面停在 23:47；照片背面画着一个钟摆，旁边写着：“钥匙在钟后”。',
    source: '实验楼 · 地下档案室',
    icon: '▧',
    accent: '#A78BFA'
  },
  {
    id: 'lab_record',
    title: '实验记录',
    category: '核心证据',
    summary: '无署名的记录显示，23:47 发生过一次未批准的校准。',
    detail: '记录缺失第一页，只留一页手写结论：“23:47 的校准未获批准，设备被人为重置。不要把这段写进公开档案。”纸页边缘有林见秋的签名缩写。',
    source: '实验楼 · 档案柜',
    icon: '▨',
    accent: '#F0A35E'
  },
  {
    id: 'tower_key',
    title: '钟楼钥匙',
    category: '关键物件',
    summary: '藏在钟摆后的黄铜钥匙，可以打开钟楼顶层的档案箱。',
    detail: '钥匙被胶带固定在钟摆背面的暗格里；只有看过旧照片背面，才会知道它不在钟楼门锁上，而在钟摆后面。',
    source: '钟楼 · 钟室',
    icon: '✦',
    accent: '#D6A85C'
  }
];

const NODES: StoryNodeDef[] = [
  {
    id: 'lib_arrival',
    sceneId: 'library',
    title: '雨夜闭馆',
    kicker: '01 / 旧图书馆',
    body: '雨点敲在彩绘玻璃上。闭馆铃已经响过，借阅台只剩一盏旧台灯。桌上压着一张泛黄的借阅卡，卡面的姓名是林见秋；窗外，钟楼在雨里沉默。你决定先从哪里开始？',
    choices: [
      {
        id: 'lib_go_desk',
        label: '走向借阅台',
        note: '台灯下压着一张借阅卡。',
        nextNodeId: 'lib_desk'
      },
      {
        id: 'lib_go_shelf',
        label: '先搜靠窗书架',
        note: '书架深处有纸张折角的反光。',
        nextNodeId: 'lib_shelf'
      }
    ]
  },
  {
    id: 'lib_desk',
    sceneId: 'library',
    title: '借阅卡',
    kicker: '02 / 旧图书馆',
    body: '借阅卡上写着 1998-10-13，姓名林见秋。卡片背面有一道被擦过的铅笔痕，像是一行日期。卡套内侧的编号，与旧档案室铁盒上的编号相同。',
    choices: [
      {
        id: 'lib_card_back',
        label: '把卡片翻到背面',
        note: '台灯下也许能看清那行铅笔字。',
        nextNodeId: 'lib_shelf',
        clueId: 'borrow_card',
        flag: 'card_back'
      },
      {
        id: 'lib_card_plain',
        label: '只抄下姓名',
        note: '先把姓名记进调查笔记。',
        nextNodeId: 'lib_shelf',
        clueId: 'borrow_card'
      }
    ]
  },
  {
    id: 'lib_shelf',
    sceneId: 'library',
    title: '折角便签',
    kicker: '03 / 旧图书馆',
    body: '靠窗书架最底层，一本 1998 年的校刊夹着一张折角便签。便签上写着：“钟楼多响一声的那晚，档案室有人。”',
    choices: [
      {
        id: 'lib_note_take',
        label: '拍下便签',
        note: '把这张纸留在证据里。',
        nextNodeId: 'lib_exit',
        clueId: 'folded_note'
      },
      {
        id: 'lib_note_leave',
        label: '只看一眼',
        note: '记住内容，不带走纸张。',
        nextNodeId: 'lib_exit'
      }
    ]
  },
  {
    id: 'lib_exit',
    sceneId: 'library',
    title: '走廊尽头',
    kicker: '04 / 旧图书馆',
    body: '图书馆的侧门通向实验楼。门缝里透出应急灯的白光，走廊尽头的档案室门牌被雨雾打湿。钟楼的方向又传来一声闷响。',
    choices: [
      {
        id: 'lib_leave',
        label: '前往实验楼',
        note: '第一章结束，实验楼开放。',
        nextNodeId: 'lab_entry'
      }
    ]
  },
  {
    id: 'lab_entry',
    sceneId: 'lab',
    title: '门禁登记',
    kicker: '05 / 实验楼',
    body: '实验楼的门禁本摊在保安桌上。登记页上，1998-10-13 的 23:47 有两道相同的临时卡记录；持卡人签名被撕去一半，只剩一个“林”字。',
    choices: [
      {
        id: 'lab_log',
        label: '翻看门禁登记',
        note: '时间线也许能从纸面补齐。',
        nextNodeId: 'lab_photo',
        clueId: 'access_log'
      },
      {
        id: 'lab_skip',
        label: '直接去旧档案室',
        note: '先看档案柜。',
        nextNodeId: 'lab_testimony'
      }
    ]
  },
  {
    id: 'lab_photo',
    sceneId: 'lab',
    title: '铁盒里的照片',
    kicker: '06 / 地下档案室',
    body: '铁盒里有一张 1998 年的旧照片：林见秋站在钟楼前，钟面停在 23:47。照片背面画着一个钟摆，旁边写着：“钥匙在钟后”。',
    choices: [
      {
        id: 'lab_photo_take',
        label: '带走照片',
        note: '照片背面的字可能是关键。',
        nextNodeId: 'lab_testimony',
        clueId: 'old_photo'
      },
      {
        id: 'lab_photo_leave',
        label: '放回铁盒',
        note: '你记住了照片，但没有留下它。',
        nextNodeId: 'lab_testimony'
      }
    ]
  },
  {
    id: 'lab_testimony',
    sceneId: 'lab',
    title: '周予的证词',
    kicker: '07 / 地下档案室',
    body: '周予在档案柜前等你。他说那晚他在钟楼听见第十三声，林见秋让他把一份实验记录藏进档案柜。“她不是失踪，她只是不想让那份记录变成别人的把柄。”',
    choices: [
      {
        id: 'lab_ask',
        label: '追问实验记录',
        note: '继续打开档案柜。',
        nextNodeId: 'lab_record'
      }
    ]
  },
  {
    id: 'lab_record',
    sceneId: 'lab',
    title: '没有署名的记录',
    kicker: '08 / 地下档案室',
    body: '档案柜最里层有一份没有署名的实验记录。最后一页写着：“23:47 的校准未获批准，设备被人为重置。不要把这段写进公开档案。”页角的缩写与借阅卡上的姓名一致。',
    choices: [
      {
        id: 'lab_record_take',
        label: '带走实验记录',
        note: '把核心证据收进档案袋。',
        nextNodeId: 'tower_gate',
        clueId: 'lab_record'
      },
      {
        id: 'lab_record_memo',
        label: '只记下结论',
        note: '记录留在柜里。',
        nextNodeId: 'tower_gate'
      }
    ]
  },
  {
    id: 'tower_gate',
    sceneId: 'tower',
    title: '钟楼顶层',
    kicker: '09 / 钟楼',
    body: '钟楼的木梯比想象中更长。顶层门锁锈住了，门缝里能看到一只停摆的钟。今晚的第十三声还没有响。',
    choices: [
      {
        id: 'tower_door',
        label: '检查门锁',
        note: '门锁没有打开，但钟室里有微弱的光。',
        nextNodeId: 'tower_clock'
      }
    ]
  },
  {
    id: 'tower_clock',
    sceneId: 'tower',
    title: '钟摆后方',
    kicker: '10 / 钟楼',
    body: '钟室中央的钟摆停在 23:47。钟摆背面有一块被胶带固定的黄铜片，但只有看过旧照片的人才会知道，那不是装饰。',
    choices: [
      {
        id: 'tower_key',
        label: '检查钟摆后方',
        note: '需要旧照片背面的提示。',
        nextNodeId: 'tower_zhou',
        clueId: 'tower_key',
        requiresClue: 'old_photo'
      },
      {
        id: 'tower_plate',
        label: '查看铭牌',
        note: '铭牌上刻着 1998-10-13。',
        nextNodeId: 'tower_zhou'
      }
    ]
  },
  {
    id: 'tower_zhou',
    sceneId: 'tower',
    title: '周予的坦白',
    kicker: '11 / 钟楼',
    body: '周予站在钟后。他说那年林见秋发现设备被重置，准备把记录交给校刊；他害怕自己被牵连，一直没敢说出真相。现在，他把决定权交给你。',
    choices: [
      {
        id: 'tower_record',
        label: '记录周予的证词',
        note: '把证词写进调查笔记。',
        nextNodeId: 'tower_final',
        flag: 'zhou_statement'
      },
      {
        id: 'tower_silent',
        label: '先不表态',
        note: '把周予的话留在钟楼里。',
        nextNodeId: 'tower_final'
      }
    ]
  },
  {
    id: 'tower_final',
    sceneId: 'tower',
    title: '第十三声',
    kicker: '12 / 钟楼',
    body: '钟楼外传来第一声钟响。周予把一份空白的公开声明放在你面前。雨停了，钟楼的灯一盏一盏亮起。你手里有能拼出那晚的线索，也有让一个人重新开始的秘密。',
    choices: [
      {
        id: 'tower_publish',
        label: '公开全部档案',
        note: '证据链完整时，真相才会被看见。',
        nextNodeId: '',
        ending: 'true_if_evidence'
      },
      {
        id: 'tower_leave',
        label: '把秘密留在钟楼',
        note: '让第十三声钟替所有人保守秘密。',
        nextNodeId: '',
        ending: 'fog'
      }
    ]
  }
];

const ENDINGS: EndingDef[] = [
  {
    id: 'ending_dawn',
    title: '晨雾散尽',
    tagline: '真结局 · 档案归位',
    body: '你把借阅卡、照片、门禁记录、实验记录、钟楼钥匙和周予的证词并排放在钟楼的窗台上。第十三声钟响完，钟面重新走动。周予在公开声明上签了字；林见秋的名字被从注销档案里移回借阅记录。旧图书馆的灯重新亮起，而那份被隐藏的校准记录，成为学院重新审查实验流程的第一份证据。',
    isTrue: true,
    accent: '#D6A85C'
  },
  {
    id: 'ending_fog',
    title: '雾锁钟楼',
    tagline: '结局 · 秘密留在雨里',
    body: '你把档案合上。钟楼的第十三声在雨里散开，天亮后没有人再提起林见秋。旧图书馆的借阅卡仍在原处，只是背面的铅笔字被新的灰尘盖住。周予说谢谢，你没有回答；你知道有些真相还在等你下次回来。',
    isTrue: false,
    accent: '#7DA7FF'
  }
];

export const STORY_CATALOG: StoryCatalog = {
  scenes: SCENES,
  clues: CLUES,
  nodes: NODES,
  endings: ENDINGS
};
