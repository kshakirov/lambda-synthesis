import LambdaSynthesis


inductive RawExpr where
  | natLit  : Nat → RawExpr
  | boolLit : Bool → RawExpr
  | add     : RawExpr → RawExpr → RawExpr
  | cmp   : RawExpr → RawExpr → RawExpr
  deriving Repr



def e1 : RawExpr :=
  .add (.natLit 3) (.natLit 5)


def e2 : RawExpr :=
  .add (.natLit 3) (.boolLit true)

def e3: RawExpr :=
  .cmp (.natLit 3) (.natLit 4)

inductive Ty where
  | nat
  | bool
  deriving Repr, DecidableEq


#check Ty.bool
#check Ty.nat
#eval Ty.nat == Ty.bool

inductive Expr : Ty → Type where
  | natLit  : Nat → Expr .nat
  | boolLit : Bool → Expr .bool
  | add     : Expr .nat → Expr .nat → Expr .nat
  | cmp : Expr .nat → Expr .nat → Expr .bool
--  | cmp : Expr .bool → Expr .bool → Expr .bool


#check Sigma

#check Expr .nat

abbrev TypedExpr := Sigma Expr


def t1 : TypedExpr :=
  ⟨Ty.nat, Expr.natLit 5⟩

def t2 : TypedExpr :=
  ⟨Ty.bool, Expr.boolLit true⟩


def elaborateNat (n : Nat) : TypedExpr :=
  ⟨Ty.nat, Expr.natLit n⟩

def elaborateBool (n : Bool) : TypedExpr :=
  ⟨Ty.bool, Expr.boolLit n⟩

def elaborateAdd (a  b :TypedExpr) : Option TypedExpr:=
  match a, b with 
  | ⟨Ty.nat, x⟩, ⟨Ty.nat, y⟩ => 
    some ⟨Ty.nat,  Expr.add x y ⟩
  |_, _ => none
     
def elaborateCmp (cmp :RawExpr ) : Option TypedExpr :=
  match cmp with 
    | RawExpr.cmp (.natLit a)  (.natLit b) =>  some ⟨Ty.bool , Expr.cmp (.natLit a) (.natLit b)⟩
    | RawExpr.cmp (.natLit a) b => do 
      let bb := elaborateCmp b 
      match bb with 
        | some ⟨Ty.nat , bbb⟩ => some ⟨Ty.bool, Expr.cmp (.natLit a) bbb⟩
        |_=> none 
    | RawExpr.cmp a (.natLit b)  => do 
      let aa := elaborateCmp a
      match aa with 
        | some ⟨Ty.nat , aaa⟩ => some ⟨Ty.bool, Expr.cmp aaa (.natLit b)⟩
        |_=> none 
    | RawExpr.cmp a  b => do 
      let aa := elaborateCmp a 
      match aa with 
        | some ⟨Ty.nat,  aaa⟩ =>  do 
          let bb := elaborateCmp b 
          match bb with 
            | some ⟨Ty.nat, bbb⟩ =>  some ⟨Ty.bool, Expr.cmp aaa bbb⟩
            |_ => none 
        |_ => none 
    |_ => none

def elaborateCmpMod (a b : TypedExpr) : Option  TypedExpr := 
  match a, b with 
  | ⟨Ty.nat, x⟩, ⟨Ty.nat, y⟩ => 
    some ⟨Ty.bool,  Expr.cmp x y ⟩
  |_, _ => none


def elaborate (e : RawExpr) : Option TypedExpr :=
  match e with
  | RawExpr.natLit n => some (elaborateNat n )
  | RawExpr.boolLit b => some (elaborateBool b)
  | RawExpr.cmp  a b => do 
    let aa := elaborate a 
    match aa with
      | some aaa => do 
        let bb := elaborate b
        match  bb with 
          | some bbb => elaborateCmpMod aaa bbb 
          |_=> none 
      |_=> none 
 
  | RawExpr.add e f =>  do 
    let  ee := elaborate e
    match ee with 
    | some eee  => do 
      let ff := elaborate f 
      match ff with 
      |some fff  => do  elaborateAdd eee fff
      |_=> none 
    |_=> none 


#eval (elaborate (.natLit 3)).map Sigma.fst

#eval (elaborate (.add (.natLit 3) (.natLit 4))).map Sigma.fst
#eval (elaborate (.add (.add (.natLit 3) (.natLit 5)) (.natLit 4))).map Sigma.fst
#eval (elaborate (.add (.add (.natLit 3) (.natLit 5)) (.natLit 4))).map Sigma.fst
#eval (elaborate (.add (.add (.natLit 3) (.natLit 5)) (.add (.natLit 3) (.natLit 5)))).map Sigma.fst



def  interpretTy  (t :Ty) : Type :=
  match t with   
  |Ty.nat => Nat
  |Ty.bool => Bool

#reduce interpretTy Ty.nat
#reduce interpretTy Ty.bool


def interpretAdd (a  b : Nat ) : Nat :=
  a + b


def interpretCmp (a b : Nat ) : Bool :=
  a < b

def interpret (expr : TypedExpr) : (interpretTy  expr.fst)  :=
  match expr with 
  | ⟨Ty.nat, Expr.natLit n ⟩ => n 
  | ⟨Ty.bool, Expr.boolLit b⟩  => b
  | ⟨Ty.nat, Expr.add a b⟩ =>      
      let aa := interpret ⟨Ty.nat, a⟩
      let bb := interpret ⟨Ty.nat, b⟩
      interpretAdd aa bb  
    
  | ⟨Ty.bool, Expr.cmp a b⟩ => 

    let aa := interpret ⟨Ty.nat, a⟩
    let bb := interpret ⟨Ty.nat, b⟩
    interpretCmp aa bb

#eval (interpret ⟨Ty.nat, Expr.natLit 3⟩)  
#eval (interpret ⟨Ty.bool, Expr.boolLit false ⟩)  
#eval (interpret ⟨Ty.nat, Expr.add (.natLit 3) (.natLit 4) ⟩)  
#eval (interpret ⟨Ty.nat, Expr.add (Expr.add (.natLit 1) (.natLit 2)) (.natLit 4) ⟩)  
#eval (interpret ⟨Ty.nat, Expr.add (Expr.add (.natLit 1) (.natLit 2)) (Expr.add (.natLit 10) (.natLit 20)) ⟩)  



