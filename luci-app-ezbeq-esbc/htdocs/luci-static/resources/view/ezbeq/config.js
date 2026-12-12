'use strict';
'require view';
'require fs';
'require ui';

const CFG = '/etc/ezbeq/ezbeq.yml';
const BAK = CFG + '.bak';
const SVC = '/etc/init.d/ezbeq';

return view.extend({
  load: () => fs.read(CFG).catch(() => ''),

  render: function (content) {
    const notify = (msg, type) => ui.addNotification(null, E('p', msg), type);

    const ta = E('textarea', {
      style: 'width:100%;height:26em;font-family:monospace;',
      wrap: 'off',
      spellcheck: 'false'
    }, content);

    const getPort = () => {
      const m = ta.value.match(/^\s*port\s*:\s*(\d+)/m);
      return m ? m[1] : '8080';
    };

    const save = E('button', {
      class: 'cbi-button cbi-button-save',
      click: ui.createHandlerFn(this, () => {
        const text = ta.value.replace(/\r\n/g, '\n');

        if (/\t/.test(text)) {
          notify(_('Not saved: the file contains tab characters. YAML requires spaces for indentation.'), 'danger');
          return;
        }

        return fs.read(CFG).catch(() => '')
          .then(old => old ? fs.write(BAK, old) : null)
          .then(() => fs.write(CFG, text))
          .then(() => notify(_('Saved. Restart the service to apply.')))
          .catch(e => notify(e.message, 'danger'));
      })
    }, _('Save'));

    const restart = E('button', {
      class: 'cbi-button cbi-button-apply',
      click: ui.createHandlerFn(this, () =>
        fs.exec(SVC, ['restart'])
          .then(() => notify(_('ezbeq restarted')))
          .catch(e => notify(e.message, 'danger')))
    }, _('Restart service'));

    const restore = E('button', {
      class: 'cbi-button cbi-button-neutral',
      click: ui.createHandlerFn(this, () =>
        fs.read(BAK)
          .then(b => { ta.value = b; notify(_('Previous version loaded into the editor. Click Save to keep it.')); })
          .catch(() => notify(_('No backup found'), 'danger')))
    }, _('Load previous version'));

    const open = E('button', {
      class: 'cbi-button',
      click: () => window.open('http://' + window.location.hostname + ':' + getPort() + '/', '_blank')
    }, _('Open ezBEQ'));

    return E('div', {}, [
      E('h2', _('ezBEQ configuration')),
      E('p', CFG),
      ta,
      E('div', { class: 'cbi-page-actions' }, [save, ' ', restart, ' ', restore, ' ', open])
    ]);
  }
});