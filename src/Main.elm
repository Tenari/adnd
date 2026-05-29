module Main exposing (..)

import Browser
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (onClick, onInput)
import Random

-- MAIN

main =
  Browser.element { init = init, update = update, view = view, subscriptions = subscriptions }

subscriptions : Model -> Sub Msg
subscriptions model =
  Sub.none

-- MODEL

genderEnum = ["Male", "Female"]

type alias Model =
  { step : Int
  , name : String
  , gender : String
  , scores : List Int
  }

init : () -> (Model, Cmd Msg)
init _ =
  ( { step = 1
    , name = ""
    , gender = "Male"
    , scores = []
    }
  , Cmd.none
  )


-- UPDATE

type Msg
  = ChangeName String
  | SetGender String
  | Roll
  | NewRolls Rolls

type alias Rolls =
  { a: Roll4d6
  , b: Roll4d6
  , c: Roll4d6
  , d: Roll4d6
  , e: Roll4d6
  }

type alias Roll4d6 =
  { one: Int
  , two: Int
  , three: Int
  , four: Int
  }

roll_abilities =
  Random.map5 Rolls roll4d6 roll4d6 roll4d6 roll4d6 roll4d6

roll4d6 =
  Random.map4 Roll4d6 d6 d6 d6 d6

d6 : Random.Generator Int
d6 =
  Random.int 1 6


update : Msg -> Model -> (Model, Cmd Msg)
update msg model =
  case msg of
    ChangeName newName ->
      ( { model | name = newName, step = if model.step == 1 then 2 else model.step }, Cmd.none)

    SetGender newGender ->
      ({ model | gender = newGender }, Cmd.none)

    Roll ->
      (model, Random.generate NewRolls roll_abilities)

    NewRolls rolls ->
      ( { model | scores = [rolls.a.one, rolls.a.two, rolls.a.three, rolls.a.four] }, Cmd.none )

-- VIEW

view : Model -> Html Msg
view model =
  div [ class "main-content" ]
    [ Html.node "link" [ Html.Attributes.rel "stylesheet", Html.Attributes.href "style.css" ] []
    , h1 [] [text "AD&D 1e Character Creator"]
    , h3 [] [text "Basic Info"]
    , p [style "display" "flex"]
      [ strong [style "width" "70px"] [text "Name"]
      , input [value model.name, onInput ChangeName, style "width" "200px"] []
      ]
    , p [style "display" "flex"]
      [ strong [style "width" "70px"] [text "Gender"]
      , select [value model.gender, onInput SetGender, style "width" "200px", style "height" "19px"]
        [ option [] [text "Male"]
        , option [] [text "Female"]
        ]
      , i [class (if model.gender == "Female" then "" else "hide"), style "margin-left" "10px", style "width" "500px"] [text "Note that female characters typically have slightly lower maximum strength scores than male characters are allowed, but are otherwise equal."]
      ]
    , div [] [ text ("known name: " ++ model.name) ]
    , div [] [ text ("known gender: " ++ model.gender) ]
    , div [] [text ("known scores:" ++ (String.fromInt (List.length model.scores)))]
    , step2 model
    ]

step2 model =
  if model.step > 1 then
    div [class "step2" ] 
    [ h3 [] [text "Abilities"]
    , p [] [text "All scores are recorded and arranged in the order the player desires. 4d6 are rolled, and the lowest die (or one of the lower) is discarded."]
    , button [onClick Roll] [text "Roll for abilities"]
    ]
  else
    span [] []
