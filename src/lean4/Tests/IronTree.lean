import LambdaSynthesis


inductive RawExpr where
  | natLit  : Nat → RawExpr
  | boolLit : Bool → RawExpr
  | add     : RawExpr → RawExpr → RawExpr
  deriving Repr



def e1 : RawExpr :=
  .add (.natLit 3) (.natLit 5)


def e2 : RawExpr :=
  .add (.natLit 3) (.boolLit true)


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
     

def elaborate (e : RawExpr) : Option TypedExpr :=
  match e with
  | RawExpr.natLit n => some ⟨Ty.nat, Expr.natLit n⟩
  | RawExpr.boolLit b => some ⟨Ty.bool, Expr.boolLit b⟩
  | RawExpr.add (RawExpr.natLit a) (RawExpr.natLit b) =>  some ⟨Ty.nat, Expr.add (Sigma.snd (elaborateNat a)) (Sigma.snd (elaborateNat b))⟩
  | RawExpr.add e (RawExpr.natLit b) =>  do 
    let  ee := elaborate e
    match ee with 
    | some ⟨Ty.nat, Expr.natLit eee ⟩ => do 
      some ⟨Ty.nat, Expr.add (Expr.natLit eee) (Sigma.snd (elaborateNat b))⟩
    |_=> none 
  | RawExpr.add (RawExpr.natLit a)  e =>  do 
    let  ee := elaborate e
    match ee with 
    | some ⟨Ty.nat, Expr.natLit eee ⟩ => do 
      some ⟨Ty.nat, Expr.add   (Sigma.snd (elaborateNat a))  (Expr.natLit eee)⟩
    |_=> none 


--                let a_e := elaborateNat(a)
  
                --  match a_e with 
                -- | some ⟨Ty.nat, ExprNatLit aa⟩ => do 
                --        let b_e := elaborate(b) 
                --        match b_e with 
                --        | some ⟨Ty.nat, ExprNatLit bb⟩ => do
                --          elaborateAdd(aa,bb)
                --        |_ => node
                -- | _=> none 

  | _ => none

#eval (elaborate (.natLit 3)).map Sigma.fst

#eval (elaborate (.add (.natLit 3) (.natLit 4))).map Sigma.fst

