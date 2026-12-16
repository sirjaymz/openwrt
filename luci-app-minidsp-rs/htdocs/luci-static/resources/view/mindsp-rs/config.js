'use strict';
'require view';
'require fs';
'require ui';

const CFG = '/etc/minidsp/config.toml';
const BAK = CFG + '.bak';
const SVC = '/etc/init.d/minidsp';

return view.extend({
  load: () => fs.read(CFG).catch(() => ''),

  render: function (content) {
    const ta = E('textarea', {
      style: 'width:100%;height:24em;font-family:monospace;', wrap: 'off'
    }, content);

    const notify = (msg, type) => ui.addNotification(null, E('p', msg), type);

    const save = E('button', {
      class: 'cbi-button cbi-button-save',
      click: ui.createHandlerFn(this, () =>
        fs.write(CFG, ta.value.replace(/\r\n/g, '\n'))
          .then(() => notify(_('Saved')))
          .catch(e => notify(e.message, 'danger')))
    }, _('Save'));

    const restart = E('button', {
      class: 'cbi-button cbi-button-apply',
      click: ui.createHandlerFn(this, () =>
        fs.exec(SVC, ['restart'])
          .then(() => notify(_('Service restarted')))
          .catch(e => notify(e.message, 'danger')))
    }, _('Restart service'));

    return E('div', {}, [
      E('h2', _('minidsp-rs configuration')),
      E('p', CFG),
      ta,
      E('div', { class: 'cbi-page-actions' }, [save, ' ', restart])
    ]);
  }
});