module Main where

import Prelude
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Web.DOM.Document (createElement, toNonElementParentNode)
import Web.DOM.Element (toEventTarget, toNode)
import Web.DOM.Node (appendChild, setTextContent)
import Web.DOM.NonElementParentNode (getElementById)
import Web.Event.EventTarget (addEventListener, eventListener)
import Web.Event.Event (EventType(..))
import Web.HTML (window)
import Web.HTML.Window (document)
import Web.HTML.HTMLDocument (toDocument)

main :: Effect Unit
main = do
  win <- window
  htmlDoc <- document win
  let doc = toDocument htmlDoc
  let nonElementParentDoc = toNonElementParentNode doc
  maybeApp <- getElementById "app" nonElementParentDoc
  maybeOfferBtn <- getElementById "offer-btn" nonElementParentDoc
  case maybeApp, maybeOfferBtn of
    Just appElement, Just offerBtnElement -> do
      clickListener <- eventListener \_ -> do
        pElement <- createElement "p" doc
        let pNode = toNode pElement
        setTextContent "Hello, world!" pNode
        let appNode = toNode appElement
        _ <- appendChild pNode appNode
        pure unit

      addEventListener
        (EventType "click")
        clickListener
        false
        (toEventTarget offerBtnElement)

    _, _ ->
      pure unit

