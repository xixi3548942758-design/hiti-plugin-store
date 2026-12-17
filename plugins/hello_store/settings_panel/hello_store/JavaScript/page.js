/**
 * 插件市场示例页 —— 导出 mount(pane, ctx)，由设置面板加载器挂载。
 * 纯界面示例：不依赖 dll，也不 import 打包产物 / 宿主共享模块。
 */
export function mount(pane) {
  pane.innerHTML = `
    <div class="hls-card">
      <h2 class="hls-title">你好，来自 HiTi 插件市场 👋</h2>
      <p class="hls-desc">
        这一页是示例插件 <b>hello_store</b> 带来的。它没有任何 dll，只是在
        <code>plugin.json</code> 里声明了一个 <code>panels</code> 设置页——
        能被插件市场正常下载、安装、启用、卸载，就说明整条链路通了。
      </p>
      <span class="hls-meta">hello_store · v1.0.0 · 纯界面插件</span>
    </div>`;
  return () => { pane.innerHTML = ''; };
}