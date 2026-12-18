import vibrator from '@ohos.vibrator';
import { Settings } from './Settings';

export class VibratorService {
  static async tap(): Promise<void> {
    if (!Settings.getBoolean('vibrate_on', true)) {
      return;
    }
    try {
      await vibrator.startVibration({ type: 'time', duration: 25 }, { id: 0, usage: 'alarm' });
    } catch (err) {
      console.error('[VibratorService] tap failed: ' + JSON.stringify(err));
      return;
    }
  }

  static async long(): Promise<void> {
    if (!Settings.getBoolean('vibrate_on', true)) {
      return;
    }
    try {
      await vibrator.startVibration({ type: 'time', duration: 120 }, { id: 0, usage: 'alarm' });
    } catch (err) {
      console.error('[VibratorService] long failed: ' + JSON.stringify(err));
      return;
    }
  }
}
