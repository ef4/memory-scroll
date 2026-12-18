import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, scrollTo, settled } from '@ember/test-helpers';
import { TrackedObject } from 'tracked-built-ins';
import RememberPaneScroll from '../src/components/remember-pane-scroll';

module('Integration | Component | remember pane scroll', function (hooks) {
  setupRenderingTest(hooks);

  test('it restores the position of the pane it is in when it returns', async function (assert) {
    const state = new TrackedObject({ showIt: false });

    await render(
      <template>
        <style type="text/css">
          .pane {
            height: 30px;
            overflow-y: scroll;
          }
          .content {
            height: 100px;
          }
        </style>

        <div class="pane">
          {{#if state.showIt}}
            <RememberPaneScroll @key="sample" class="content">
              sample content
            </RememberPaneScroll>
          {{/if}}
        </div>
      </template>,
    );

    state.showIt = true;
    await settled();
    assert.dom('.content').hasText('sample content');
    await scrollTo('.pane', 0, 50);
    state.showIt = false;
    await settled();
    assert.dom('.content').doesNotExist();
    state.showIt = true;
    await settled();
    assert.equal(document.querySelector('.pane')!.scrollTop, 50);
  });
});
