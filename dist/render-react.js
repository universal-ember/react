import Component from '@glimmer/component';
import { setComponentTemplate } from '@ember/component';
import { registerDestructor } from '@ember/destroyable';
import { getOwner, setOwner } from '@ember/owner';
import { precompileTemplate } from '@ember/template-compilation';
import { waitForPromise } from '@ember/test-waiters';
import { macroCondition, isTesting } from '@embroider/macros';
import Modifier from 'ember-modifier';
import React, { act } from 'react';
import { createRoot } from 'react-dom/client';

function makeRenderable(ReactComponent) {
  class ReactRoot extends Component {
    get props() {
      const owner = getOwner(this);
      const props = this.args.props ? {
        ...this.args.props
      } : {
        ...this.args
      };
      if (owner) {
        setOwner(props, owner);
      }
      return props;
    }
  }
  return setComponentTemplate(
  /**
   * We *must* create an element to render in to.
   * react-dom specifically does not allow rendering in to a fragment.
   *
   * https://github.com/facebook/react/issues/25101
   */
  precompileTemplate("<div {{mount ReactComponent this.props}}></div>", {
    strictMode: true,
    scope: () => ({
      ReactComponent,
      mount
    })
  }), ReactRoot);
}
class mount extends Modifier {
  #root;
  modify(element, [component, props]) {
    if (!this.#root) {
      this.#root = createRoot(element);
      /**
       * ember-modifier@4 does not call `willDestroy` on class-based modifiers;
       * only destructors registered via `registerDestructor` run on teardown.
       */
      registerDestructor(this, () => this.#root?.unmount());
    }
    const toRender = React.createElement(component, props);

    /**
     * Subsequent re-renders will diff and replace contents as needed.
     */
    if (macroCondition(isTesting())) {
      // eslint-disable-next-line @typescript-eslint/no-unsafe-member-access
      window.IS_REACT_ACT_ENVIRONMENT = true;
      act(() => {
        this.#root?.render(toRender);
      });
    } else {
      this.#root.render(toRender);
    }

    /**
     * For ember's test waiter system.
     * We don't know how long a react component will take to render,
     * but it often doesn't finish synchronously.
     *
     * Waiting until the next animation frame before test executions continues.
     */
    waitForPromise((async () => {
      await new Promise(resolve => {
        requestAnimationFrame(resolve);
      });
    })());
  }
}

export { makeRenderable };
//# sourceMappingURL=render-react.js.map
