module Main where

import Prelude
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Web.DOM.Document (createElement, toNonElementParentNode)
import Web.DOM.Element (Element, toEventTarget, toNode, setAttribute)
import Web.DOM.Node (appendChild, setTextContent)
import Web.DOM.NonElementParentNode (getElementById)
import Web.Event.EventTarget (addEventListener, eventListener)
import Web.Event.Event (EventType(..))
import Web.HTML (window)
import Web.HTML.Window (document)
import Web.HTML.HTMLDocument (toDocument)

foreign import createOfferFFI :: (String -> Effect Unit) -> Effect Unit
foreign import renderQRFFI :: Element -> String -> Effect Unit

main :: Effect Unit
main = do
  win <- window
  htmlDoc <- document win
  let doc = toDocument htmlDoc
  let nonElementParentDoc = toNonElementParentNode doc
  maybeApp <- getElementById "app" nonElementParentDoc
  maybeOfferBtn <- getElementById "offer-btn" nonElementParentDoc
  maybeAnswerBtn <- getElementById "answer-btn" nonElementParentDoc
  maybeCanvas <- getElementById "qr-canvas" nonElementParentDoc
  case maybeApp, maybeOfferBtn, maybeAnswerBtn, maybeCanvas of
    Just appElement, Just offerBtnElement, Just answerBtnElement, Just canvasElement -> do
      let
        hideButtons = do
          setAttribute "style" "display: none;" offerBtnElement
          setAttribute "style" "display: none;" answerBtnElement

      offerClickListener <- eventListener \_ -> do
        hideButtons
        createOfferFFI \offerStr -> do
          pElement <- createElement "pre" doc
          let pNode = toNode pElement

          setTextContent offerStr pNode

          let appNode = toNode appElement
          _ <- appendChild pNode appNode
          renderQRFFI canvasElement offerStr

      answerClickListener <- eventListener \_ -> do
        hideButtons
        pure unit

      addEventListener
        (EventType "click")
        offerClickListener
        false
        (toEventTarget offerBtnElement)

      addEventListener
        (EventType "click")
        answerClickListener
        false
        (toEventTarget answerBtnElement)

    _, _, _, _ ->
      pure unit

