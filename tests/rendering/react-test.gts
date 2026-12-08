import { tracked } from '@glimmer/tracking';
import { render, rerender } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import {
  Greet,
  GreetMultiple,
  HelloWorld,
  WithEffect,
} from '#react/hello-world.tsx';
import { makeRenderable } from '#src/index.ts';

class State {
  @tracked show = true;
}

module('makeRenderable', function (hooks) {
  setupRenderingTest(hooks);

  test('it works', async function (assert) {
    const Hello = makeRenderable(HelloWorld);

    await render(<template><Hello /></template>);

    assert.dom().hasText('hello world');
  });

  test('takes an argument', async function (assert) {
    const Hello = makeRenderable(Greet);

    await render(<template><Hello @who="Ember" /></template>);

    assert.dom().hasText('hello, Ember');
  });

  test('takes multiple arguments', async function (assert) {
    const Hello = makeRenderable(GreetMultiple);

    await render(<template><Hello @greet="Welcome" @who="Ember" /></template>);

    assert.dom().hasText('Welcome, Ember');
  });

  test('takes multiple arguments with incorrect types', async function (assert) {
    const Hello = makeRenderable(GreetMultiple);

    await render(<template><Hello @greet={{2}} @who={{56}} /></template>);

    assert.dom().hasText('2, 56');
  });

  test('takes props object', async function (assert) {
    const Hello = makeRenderable(GreetMultiple);

    await render(
      <template>
        <Hello @props={{Object greet="Welcome" who="Ember"}} />
      </template>,
    );

    assert.dom().hasText('Welcome, Ember');
  });

  test('takes props object with incorrect types', async function (assert) {
    const Hello = makeRenderable(GreetMultiple);

    await render(
      <template><Hello @props={{Object greet=2 who=56}} /></template>,
    );

    assert.dom().hasText('2, 56');
  });

  test('unmounts the react root when removed from the DOM', async function (assert) {
    const Effect = makeRenderable(WithEffect);
    const state = new State();
    const onCleanup = () => assert.step('cleanup');

    await render(
      <template>
        {{#if state.show}}
          <Effect @onCleanup={{onCleanup}} />
        {{/if}}
      </template>,
    );

    assert.dom().hasText('with effect');
    assert.verifySteps([]);

    state.show = false;
    await rerender();

    assert.dom().hasNoText();
    assert.verifySteps(['cleanup']);
  });
});
