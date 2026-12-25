import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_DARK);
    hilog.info(DOMAIN, 'WuGang', '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'WuGang', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'WuGang', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      try {
        windowStage.getMainWindowSync().setWindowSystemBarProperties({
          statusBarColor: '#050A14',
          navigationBarColor: '#050A14',
          statusBarContentColor: '#F5EDD8',
          navigationBarContentColor: '#F5EDD8'
        });
      } catch (error) {
        hilog.warn(DOMAIN, 'WuGang', 'System bar style skipped.');
      }
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, 'WuGang', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, 'WuGang', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, 'WuGang', '%{public}s', 'Ability onBackground');
  }
}
