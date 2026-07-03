import { BreezemoonRepository } from '../repository/BreezemoonRepository';
import { Breezemoon } from '../model/Breezemoon';

@Observed
export class BreezemoonViewModel {
  breezemoons: Breezemoon[] = [];
  isLoading: boolean = false;
  showPublishDialog: boolean = false;
  publishContent: string = '';
  isPublishing: boolean = false;

  private breezemoonRepo: BreezemoonRepository = BreezemoonRepository.getInstance();

  async loadBreezemoons(): Promise<void> {
    if (this.isLoading) return;

    this.isLoading = true;

    try {
      const response = await this.breezemoonRepo.getBreezemoons();

      if (response.code === 0 && response.data) {
        this.breezemoons = response.data;
      }
    } catch (err) {
      // 加载清风明月失败
    } finally {
      this.isLoading = false;
    }
  }

  async publish(): Promise<boolean> {
    const content = this.publishContent.trim();
    if (!content || this.isPublishing) return false;

    this.isPublishing = true;

    try {
      const response = await this.breezemoonRepo.publish(content);

      if (response.code === 0) {
        this.publishContent = '';
        this.showPublishDialog = false;
        await this.loadBreezemoons();
        return true;
      }
      return false;
    } catch (err) {
      return false;
    } finally {
      this.isPublishing = false;
    }
  }
}
