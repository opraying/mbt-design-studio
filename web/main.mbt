///|
/// Web Browser DOM entrypoint for Design System Studio (`UiNativeDom` + `UiKit`).

///|
fn main {
  let doc_any = @JsRuntime.global_this().get_prop("document")
  if !@JsRuntime.is_object(doc_any) {
    return
  }
  let doc : @Dom.Document = @JsRuntime.from_any(doc_any)
  let container_opt = doc.get_element_by_id("app") catch { _ => None }
  let container = match container_opt {
    Some(el) => el
    None => {
      let body_any = doc.as_any().get_prop("body")
      if @JsRuntime.is_object(body_any) {
        let body : @Dom.Element = @JsRuntime.from_any(body_any)
        body
      } else {
        return
      }
    }
  }
  let hub = @UiNative.DeviceHub::new()
  let (_surface, _root) = @UiNativeDom.mount(
    doc,
    container,
    @StudioApp.studio_app(hub),
    (),
    device_hub=hub,
  )
}
