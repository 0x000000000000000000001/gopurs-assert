module Test.Main where

import Prelude

import Effect (Effect)
import Effect.Exception (catchException, message)
import Partial.Unsafe (unsafeCrashWith)
import Test.Assert
  ( assert
  , assert'
  , assertEqual
  , assertEqual'
  , assertFalse
  , assertFalse'
  , assertThrows
  , assertThrows'
  , assertTrue
  , assertTrue'
  )

expectFailure :: String -> Effect Unit -> Effect Unit
expectFailure expected action = do
  actual <- catchException (pure <<< message) do
    action
    pure "NO_EXCEPTION"
  assertEqual { actual, expected }

main :: Effect Unit
main = do
  -- Passing assertions
  assert true
  assert' "custom pass" true
  assertTrue true
  assertTrue' "custom true" true
  assertFalse false
  assertFalse' "custom false" false

  -- assertEqual and assertEqual' across types
  assertEqual { actual: 42, expected: 42 }
  assertEqual' "int eq" { actual: -7, expected: -7 }
  assertEqual { actual: "hello", expected: "hello" }
  assertEqual' "string eq" { actual: "a\nb", expected: "a\nb" }
  assertEqual { actual: true, expected: true }
  assertEqual' "bool eq" { actual: false, expected: false }
  assertEqual { actual: [1, 2, 3], expected: [1, 2, 3] }
  assertEqual' "array eq" { actual: ["x", "y"], expected: ["x", "y"] }
  assertEqual { actual: { a: 1, b: "ok" }, expected: { a: 1, b: "ok" } }
  assertEqual' "record eq" { actual: { flag: true, items: [1, 2] }, expected: { flag: true, items: [1, 2] } }

  -- assertThrows and assertThrows' on throwing pure functions
  assertThrows \_ -> (unsafeCrashWith "kaboom" :: Int)
  assertThrows' "must throw" \_ -> (unsafeCrashWith "kaboom" :: String)

  -- Failing assertion paths verified via catchException
  expectFailure "Assertion failed" (assert false)
  expectFailure "boom" (assert' "boom" false)
  expectFailure "Expected: true\nActual:   false" (assertTrue false)
  expectFailure "flag check\nExpected: true\nActual:   false" (assertTrue' "flag check" false)
  expectFailure "Expected: false\nActual:   true" (assertFalse true)
  expectFailure "flag check\nExpected: false\nActual:   true" (assertFalse' "flag check" true)
  expectFailure "Expected: 2\nActual:   1" (assertEqual { actual: 1, expected: 2 })
  expectFailure "mismatch\nExpected: \"b\"\nActual:   \"a\"" (assertEqual' "mismatch" { actual: "a", expected: "b" })
  expectFailure "Assertion failed: An error should have been thrown" (assertThrows \_ -> 42)
  expectFailure "no throw" (assertThrows' "no throw" \_ -> "ok")
