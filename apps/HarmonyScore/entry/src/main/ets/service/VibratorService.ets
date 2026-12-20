import vibrator from '@ohos.vibrator';
import { Settings } from './Settings';

export class VibratorService {
  static async tap(): Promise<void> {
    try {
      const on: boolean = await Settings.getBoolean('vibrate_on', true);
      if (!on) {
        return;
      }
      await vibrator.startVibration({ type: 'time', duration: 20 }, { id: 0, usage: 'unknown' });
    } catch (e) {
      console.error('VibratorService tap failed: ' + JSON.stringify(e));
      return;
    }
  }

  static async long(): Promise<void> {
    try {
      const on: boolean = await Settings.getBoolean('vibrate_on', true);
      if (!on) {
        return;
      }
      await vibrator.startVibration({ type: 'time', duration: 80 }, { id: 0, usage: 'unknown' });
    } catch (e) {
      console.error('VibratorService long failed: ' + JSON.stringify(e));
      return;
    }
  }
}
