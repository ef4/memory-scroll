import paneScroll from '../modifiers/remember-pane-scroll.ts';
import type { TemplateOnlyComponent } from '@ember/component/template-only';

const RememberPaneScroll: TemplateOnlyComponent<{
  Element: HTMLElement;
  Args: { key: string | number };
  Blocks: {
    default: [];
  };
}> = <template>
  <div {{paneScroll key=@key}} ...attributes>
    {{yield}}
  </div>
</template>;

export default RememberPaneScroll;
