module Main where

import Prelude
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Web.DOM.Document (Document, createElement, toNonElementParentNode)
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
foreign import startScanFFI :: Element -> (String -> Effect Unit) -> (String -> Effect Unit) -> Effect Unit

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
    Just app, Just offerBtn, Just answerBtn, Just canvas -> do
      initApp { doc, app, offerBtn, answerBtn, canvas }

    _, _, _, _ ->
      pure unit

type AppEnv =
  { doc :: Document
  , app :: Element
  , offerBtn :: Element
  , answerBtn :: Element
  , canvas :: Element
  }

initApp :: AppEnv -> Effect Unit
initApp env = do
  let
    hideButtons = do
      setAttribute "style" "display: none;" env.offerBtn
      setAttribute "style" "display: none;" env.answerBtn

  offerClickListener <- eventListener \_ -> do
    hideButtons
    createOfferFFI \offerStr -> do
      preElement <- createElement "pre" env.doc
      let preNode = toNode preElement

      setTextContent offerStr preNode

      let appNode = toNode env.app
      _ <- appendChild preNode appNode
      renderQRFFI env.canvas offerStr

  answerClickListener <- eventListener \_ -> do
    hideButtons
    ( startScanFFI env.app
        ( \scannedSdp -> do
            preElement <- createElement "pre" env.doc
            let preNode = toNode preElement

            setTextContent scannedSdp preNode

            let appNode = toNode env.app
            _ <- appendChild preNode appNode
            pure unit
        )
        ( \errorMsg -> do
            errorDiv <- createElement "div" env.doc
            setTextContent ("Something went wrong: " <> errorMsg) (toNode errorDiv)
            _ <- appendChild (toNode errorDiv) (toNode env.app)
            pure unit
        )
    )

  addEventListener
    (EventType "click")
    offerClickListener
    false
    (toEventTarget env.offerBtn)

  addEventListener
    (EventType "click")
    answerClickListener
    false
    (toEventTarget env.answerBtn)
