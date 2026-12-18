import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, scrollTo, settled } from '@ember/test-helpers';
import { TrackedObject } from 'tracked-built-ins';
import rememberPaneScroll from '../src/modifiers/remember-pane-scroll';

function pane(): Element {
  return document.querySelector('.pane')!;
}

module('Integration | Modifier | rememberPaneScroll', function (hooks) {
  setupRenderingTest(hooks);

  test('it restores the position of the pane the content is in when the content returns', async function (assert) {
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
            <div class="content" {{rememberPaneScroll key="sample"}}>
              sample content
            </div>
          {{/if}}
        </div>
      </template>,
    );

    state.showIt = true;
    await settled();
    await scrollTo('.pane', 0, 50);
    state.showIt = false;
    await settled();
    assert.dom('.content').doesNotExist();
    assert.equal(pane().scrollTop, 0, 'the empty pane has nowhere to scroll');
    state.showIt = true;
    await settled();
    assert.equal(pane().scrollTop, 50);
  });

  test('it keeps a position per key while the pane stays', async function (assert) {
    const state: { showIt: string | false } = new TrackedObject({
      showIt: false,
    });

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
            <div class="content" {{rememberPaneScroll key=state.showIt}}>
              {{state.showIt}}
            </div>
          {{/if}}
        </div>
      </template>,
    );

    state.showIt = 'first';
    await settled();
    await scrollTo('.pane', 0, 50);
    state.showIt = false;
    await settled();
    state.showIt = 'second';
    await settled();
    assert.equal(pane().scrollTop, 0, 'a new key starts at the top');
    await scrollTo('.pane', 0, 20);
    state.showIt = false;
    await settled();
    state.showIt = 'first';
    await settled();
    assert.equal(pane().scrollTop, 50);
    state.showIt = 'second';
    await settled();
    assert.equal(pane().scrollTop, 20, 'and when the key changes in place');
  });

  test('it skips ancestors that do not scroll', async function (assert) {
    const state = new TrackedObject({ showIt: false });

    await render(
      <template>
        <style type="text/css">
          .pane {
            height: 30px;
            overflow-y: auto;
          }
          .content {
            height: 100px;
          }
        </style>

        <div class="pane">
          <div class="wrapper">
            {{#if state.showIt}}
              <div class="content" {{rememberPaneScroll key="sample"}}>
                sample content
              </div>
            {{/if}}
          </div>
        </div>
      </template>,
    );

    state.showIt = true;
    await settled();
    await scrollTo('.pane', 0, 50);
    state.showIt = false;
    await settled();
    state.showIt = true;
    await settled();
    assert.equal(pane().scrollTop, 50);
  });

  test('it uses the document when no ancestor scrolls', async function (assert) {
    const state = new TrackedObject({ showIt: false });

    await render(
      <template>
        <style type="text/css">
          body {
            height: 30000px;
          }
          /* the test runner's container scrolls, so it would be the pane */
          #ember-testing-container {
            overflow: visible !important;
          }
        </style>

        {{#if state.showIt}}
          <div {{rememberPaneScroll key="sample"}}></div>
        {{/if}}
      </template>,
    );

    state.showIt = true;
    await settled();
    await scrollTo(document.documentElement, 0, 50);
    state.showIt = false;
    await settled();
    await scrollTo(document.documentElement, 0, 0);
    state.showIt = true;
    await settled();
    assert.equal(document.documentElement.scrollTop, 50);
  });
});
