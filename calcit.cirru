
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |reel.calcit/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'Leaf $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Leaf (:line String)
            :branch $ List app.comp.container/Leaf
          :examples $ []
          :schema $ quote EnumDef
        'LeafChild $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion LeafChild respo.schema/Element respo.schema/Component
          :examples $ []
          :schema $ quote UnionDef
        'codearea-lifecycle! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn codearea-lifecycle! (mount?) (raise "|codearea requires the browser JavaScript target")
          :examples $ []
          :ffi $ {} (:target :browser)
            :js $ {}
              :inline "|(mount) => { const element = document.querySelector(\".draft\"); if (mount) { codearea.codearea(element); } else { codearea.teardownCodearea(element); } }"
              :modules $ {} $ :codearea |@mvc-works/codearea
          :schema $ quote $ Fn Bool (-> Unit) (:features :js-ffi)
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (reel on-control)
            let
                store $ :store reel
                states $ :states store
                cursor $ decode-map-as
                  .unwrap-or (get states :cursor) ([])
                  List respo.schema/CoordKey
                state $ match (get states :data)
                  (:some raw) (schema/decode-draft raw)
                  (:none) schema/default-draft
              div
                {} $ :style $ merge ui/global ui/fullscreen ui/row
                div
                  {} $ :style ui/expand
                  comp-leaf
                    parse-leaves $ .map
                      .split-lines $ :draft state
                      fn (x) (trim-line x)
                    , 0
                space-x 8
                if
                  not $ :hide-input? state
                  Some $ comp-editor state cursor
                  , None
                div ({})
                  a $ {}
                    :style $ merge ui/link $ {} (:position :absolute) (:right 8) (:bottom 8)
                    :inner-text |View
                    :on-click $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/Op $ -> Unit
                        -> Unit
                      d! $ schema/Op :draft cursor $ struct-with state
                        :hide-input? $ not $ :hide-input? state
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control
                  , None
          :examples $ []
          :schema $ quote $ Fn (reel.typed/State schema/Op schema/Store)
            Fn reel.typed/Control $ -> Unit
            -> respo.schema/Component
            :features :state
        'comp-editor $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-editor (state cursor)
            [] (effect-text)
              textarea $ {}
                :value $ :draft state
                :class-name |draft
                :placeholder |Content
                :style $ merge ui/expand ui/textarea $ {} (:font-family ui/font-code)
                :on-input $ fn (e d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn schema/Op $ -> Unit
                    -> Unit
                  d! $ schema/Op :draft cursor $ struct-with state
                    :draft $ decode-map-as (:value e) 'String
          :examples $ []
          :schema $ quote $ Fn schema/Draft (List respo.schema/CoordKey) (-> respo.schema/Component)
        'comp-leaf $ %{} 'CodeEntry (:doc "|递归子节点是 Element 或 Component，保留 Respo 所需的原始子节点值。")
          :code $ quote $ defcomp comp-leaf (leaves level)
            div
              {} $ :style $ merge
                {}
                  :border $ str "|1px solid " $ hsl 170 80 98 0.3
                  :border-radius "|0 12px 0 24px"
                  :padding "|4px 8px 12px 8px"
                  :background-color "|rgb(102,102,102)"
                  :color |white
                if (> level 0)
                  {} (:margin-left |8px) (:margin-bottom |16px)
                  .empty $ {} (:margin-left |8px) (:margin-bottom |16px)
              , & $ -> leaves $ map-indexed
                fn (idx line)
                  hint-fn $ Fn Number Leaf $ -> LeafChild
                  match line
                    (:branch children)
                      comp-leaf children $ inc level
                    (:line text)
                      div
                        {} (:class-name |leaf-line) (:tab-index 0)
                          :style $ {} (:padding-left 6) (:margin-left 2)
                        if (.blank? text)
                          div
                            {} $ :style $ {}
                              :color $ hsl 0 0 100 0.1
                              :user-select :none
                            <> |_
                          <> text
          :examples $ []
          :schema $ quote $ Fn (List Leaf) Number (-> respo.schema/Component)
        'effect-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect effect-text () (action el a)
            match (decode-map-as action 'Tag)
              :mount $ codearea-lifecycle! true
              :unmount $ codearea-lifecycle! false
              _ &unit
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Effect)
        'indentation $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def indentation "|  "
          :examples $ []
          :schema $ quote String
        'pack-buffer $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn pack-buffer (acc buffer)
            if (empty? buffer) acc $ .append acc $ Leaf :branch (parse-leaves buffer)
          :examples $ []
          :schema $ quote $ Fn (List Leaf) (List String)
            -> $ List Leaf
        'parse-leaves $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-leaves (lines0)
            loop
                acc $ []
                buffer $ []
                indented? false
                gap? false
                lines lines0
              hint-fn $ Fn (List Leaf) (List String) Bool Bool (List String)
                -> $ List Leaf
              if (empty? lines) (pack-buffer acc buffer)
                let
                    l0 $ .unwrap $ first lines
                  if (.blank? l0)
                    if indented?
                      recur acc (conj buffer l0) true false $ rest lines
                      recur acc buffer false true $ rest lines
                    if indented?
                      if (.starts-with? l0 indentation)
                        recur acc
                          conj buffer $ .strip-prefix l0 indentation
                          , true false $ rest lines
                        recur
                          conj (pack-buffer acc buffer) (Leaf :line l0)
                          .empty buffer
                          , false false $ rest lines
                      if (.starts-with? l0 indentation)
                        recur acc
                          conj buffer $ .strip-prefix l0 indentation
                          , true false $ rest lines
                        recur
                          conj
                            if gap?
                              conj acc $ Leaf :line &newline
                              , acc
                            Leaf :line l0
                          .empty buffer
                          , false false $ rest lines
          :examples $ []
          :schema $ quote $ Fn (List String)
            -> $ List Leaf
          :tests $ [] $ %{} 'TestEntry (:name |legacy-layout)
            :code $ quote $ do
              assert= ([])
                parse-leaves $ []
              assert=
                [] (Leaf :line |one) (Leaf :line |two)
                parse-leaves $ [] |one |two
              assert=
                [] (Leaf :line |one) (Leaf :line &newline) (Leaf :line |two)
                parse-leaves $ [] |one | |two
              assert=
                [] (Leaf :line |one)
                  Leaf :branch $ [] (Leaf :line |two)
                    Leaf :branch $ [] $ Leaf :line |three
                  Leaf :line |four
                parse-leaves $ [] |one "|  two" "|    three" | |four
              , &unit
        'trim-line $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn trim-line (text)
            raise "|trim-line requires the browser JavaScript target"
          :examples $ []
          :ffi $ {} (:target :browser)
            :js $ {} $ :inline "|(text) => text.trimEnd()"
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            respo.util.format :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp defeffect <> >> div button textarea span input a
            respo.comp.space :refer $ space-x
            app.config :refer $ dev?
            app.schema :as schema
            reel.comp.reel :refer $ comp-typed-reel
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'Site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Site (:storage-key String)
          :examples $ []
          :schema $ quote StructDef
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site (Site :storage-key |workflow)
          :examples $ []
          :schema $ quote Site
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :examples $ []
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'dispatch-op! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch-op! (op)
            when config/dev? $ println |Dispatch: op
            reset! *reel $ typed/record-op updater @*reel op (generate-id!) (shared/now-ms)
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () (calcit.js/load-console-formatter!)
            println "|Running mode:" $ if config/dev? |dev |release
            render-app!
            watch-reel!
            listen-devtools! |k on-control!
            match
              js-nullish->option $ .get-item (host/window-local-storage) (:storage-key config/site)
              (:none) &unit
              (:some raw)
                match
                  try-parse-cirru-edn-as raw $ Map Tag $ Map respo.schema/CoordKey schema/StateValue
                  (:ok parsed)
                    dispatch-op! $ schema/Op :hydrate-storage $ schema/decode-store parsed
                  (:err _) &unit
            host/add-event-listener! |beforeunload $ fn (event)
              hint-fn $ Fn host/EventHost $ -> Unit
              (fn () (persist-storage!))
            repeat! 60 $ fn () $ persist-storage!
            println "|App started."
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def mount-target (query-mount-target)
          :examples $ []
          :schema $ quote $ JsNullish respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-control! (control)
            reset! *reel $ typed/apply-control updater @*reel control
            , &unit
          :examples $ []
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :state)
        'persist-storage! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-storage! ()
            .set-item! (host/window-local-storage) (:storage-key config/site)
              format-cirru-edn $ schema/store-wire $ :store @*reel
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'query-mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn query-mount-target ()
            let
                document $ js-cast js/document 'respo.dom/DomDocument
              document .query-selector |.app
          :examples $ []
          :schema $ quote $ Fn
            -> $ JsNullish respo.dom/DomElement
            :features :js-ffi
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (remove-watch! *reel :changes) (clear-cache!) (watch-reel!)
            reset! *reel $ typed/refresh updater @*reel schema/store
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render! mount-target
              comp-container @*reel $ fn (op) (on-control! op)
              , dispatch-op!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'repeat! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn repeat! (duration cb)
            host/set-interval! cb $ * 1000 duration
            , &unit
          :examples $ []
          :schema $ quote $ Fn Number
            Fn $ -> Unit
            -> Unit
        'watch-reel! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn watch-reel! ()
            add-watch! *reel :changes $ fn (reel prev)
              hint-fn $ Fn (typed/State schema/Op schema/Store) (typed/State schema/Op schema/Store) (-> Unit)
              render-app!
              , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require
            respo.core :refer $ render! clear-cache!
            app.comp.container :refer $ comp-container
            app.updater :refer $ updater
            app.schema :as schema
            reel.util :refer $ listen-devtools!
            reel.typed :as typed
            app.config :as config
            js-ffi.browser :as host
            js-ffi.shared :as shared
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'Draft $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Draft (:draft String) (:hide-input? Bool)
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry
          :doc "|Draft updates carry a typed Draft. States carries the recursive Respo/Reel state value, and hydration accepts a decoded Store."
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) StateValue
            :draft (List respo.schema/CoordKey) app.schema/Draft
            :hydrate-storage app.schema/Store
          :examples $ []
          :schema $ quote EnumDef
        'StateValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion StateValue Bool Number String Tag Draft (List StateValue) (Map respo.schema/CoordKey StateValue)
          :examples $ []
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :doc "|State tree keys follow Respo CoordKey. StateValue enumerates widget payloads, including typed drafts and legacy data."
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey app.schema/StateValue
          :examples $ []
          :schema $ quote StructDef
        'decode-draft $ %{} 'CodeEntry
          :doc "|Validate legacy saved draft maps and current Draft fields at the open UI-state boundary; only missing local state defaults. Business draft and visibility remain concrete."
          :code $ quote $ defn decode-draft (raw)
            if (nil? raw) default-draft $ match (try-struct->map raw)
              (:some m)
                decode-map-as m $ quote app.schema/Draft
              (:none)
                decode-map-as raw $ quote app.schema/Draft
          :examples $ []
          :schema $ quote $ Fn Input (-> Draft) (:generics Input) (:open :decode)
        'decode-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-store (raw)
            let
                fields $ decode-map-as
                  match (try-struct->map raw)
                    (:some m) m
                    (:none) raw
                  Map Tag Dynamic
                states $ match (get fields :states)
                  (:some value)
                    decode-map-as value $ Map respo.schema/CoordKey Dynamic
                  (:none) (raise "|Missing :states in saved store")
                normalized $ match (get states :data)
                  (:none) states
                  (:some draft)
                    assoc states :data $ decode-draft draft
              decode-map-as (assoc fields :states normalized) 'app.schema/Store
          :examples $ []
          :schema $ quote $ Fn Input (-> Store) (:generics Input) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |legacy-draft-preservation)
            :code $ quote $ let
                raw $ {} $ :states
                  {}
                    :cursor $ []
                    :data $ {} (:draft "|one\n  two") (:hide-input? true)
                    :reel $ {} $ :data 2
                restored $ decode-store raw
                draft $ decode-draft $ .unwrap
                  get (:states restored) :data
              assert= "|one\n  two" $ :draft draft
              assert= true $ :hide-input? draft
              assert=
                {} $ :data 2
                .unwrap $ get (:states restored) :reel
              assert= restored $ decode-store restored
              assert= restored $ decode-store $ .unwrap
                try-parse-cirru-edn-as
                  format-cirru-edn $ store-wire restored
                  Map Tag $ Map respo.schema/CoordKey StateValue
              assert= default-draft $ decode-draft nil
              assert= default-draft $ .unwrap $ get
                :states $ decode-store $ {}
                  :states $ {} $ :data nil
                , :data
              , &unit
        'default-draft $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def default-draft (Draft :draft | :hide-input? false)
          :examples $ []
          :schema $ quote Draft
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            Store :states $ {} $ :cursor ([])
          :examples $ []
          :schema $ quote Store
        'store-wire $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn store-wire (store)
            let
                states $ :states store
              {} $ :states $ match (get states :data)
                (:none) states
                (:some draft)
                  let
                      typed $ decode-draft draft
                    assoc states :data $ decode-map-as
                      {}
                        :draft $ :draft typed
                        :hide-input? $ :hide-input? typed
                      , StateValue
          :examples $ []
          :schema $ quote $ Fn Store
            -> $ Map Tag $ Map respo.schema/CoordKey StateValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor state)
                schema/decode-store $ struct-with store $ :states
                  decode-map-as
                    update-state-tree (:states store) cursor state
                    Map respo.schema/CoordKey app.schema/StateValue
              (:draft cursor state)
                recur store (schema/Op :states cursor state) op-id op-time
              (:hydrate-storage saved) saved
          :examples $ []
          :schema $ quote $ Fn schema/Store schema/Op String Number (-> schema/Store)
          :tests $ [] $ %{} 'TestEntry (:name |root-and-reel-state)
            :code $ quote $ let
                edited $ updater schema/store
                  schema/Op :states ([]) (schema/Draft :draft |hello :hide-input? false)
                  , |op-1 0
                debugged $ updater edited
                  schema/Op :states ([] :reel 1)
                    {} $ :expanded? true
                  , |op-2 1
              assert= |hello $ :draft $ schema/decode-draft
                .unwrap $ get (:states debugged) :data
              assert= debugged $ updater schema/store (schema/Op :hydrate-storage debugged) |op-3 2
              , &unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require (app.schema :as schema)
            respo.cursor :refer $ update-state-tree
