import LambdaSynthesis
import Parser.Lexer

def readSource  (path :  System.FilePath)  :  IO Unit := do 
  let content ←  IO.FS.readFile path
  IO.println content

def forEachInSource (str :String) : Array String :=     Id.run do                                   
  let mut words : Array String := #[]
  let mut word := ""
  for c in str do     
    match c with 
    | ' ' => 
        words:= words.push word 
        word := ""
    | _  => word := word.push c
  
  return words

#eval testMe

#print IO.FS.readFile

#eval readSource "./Parser/Lexer.lean"


#check String.Pos
#check String.Iterator


def source : String := "push 123 add 345 256"

#eval source.startPos
#eval source.endPos
#eval  source.startPos.get (by decide)
#eval  (source.startPos.next (by decide)).get (by decide)

#eval forEachInSource source

def main : IO Unit :=
  IO.println "OK: test runner started and imported LambdaSynthesis."

inductive Token where 
|push 
|add
|number : Nat -> Token 
deriving Repr


#eval Token.push
#eval Token.number 123

#eval "123".toNat?

def classify  (word: String) : Option Token :=
  match word  with 
  |"push" => some Token.push
  |"add" => some Token.add
  | n => match n.toNat? with 
    |some x => Token.number x 
    |none => none 


#eval classify "push"


for 
