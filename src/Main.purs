module Main where

import Prelude
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Web.DOM.Document (createElement, toNonElementParentNode)
import Web.DOM.Element (toNode)
import Web.DOM.Node (appendChild, setTextContent)
import Web.DOM.NonElementParentNode (getElementById)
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
  case maybeApp of
    Nothing ->
      pure unit
    Just appElement -> do
      pElement <- createElement "p" doc
      let pNode = toNode pElement
      setTextContent "Hello, world!" pNode
      let appNode = toNode appElement
      _ <- appendChild pNode appNode
      pure unit

