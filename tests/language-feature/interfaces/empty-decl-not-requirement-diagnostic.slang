// A stray `;` in an interface body is not an interface requirement. A type that misses a real
// requirement next to it gets one missing-member error for that requirement and none for the `;`.

//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):

interface IBar
{
    ;
    __generic<T> ;
    int getValue();
//CHECK:^^^^^^^^ see declaration of 'getValue'
}

struct Bar : IBar
//CHECK:     ^^^^ missing interface member
//CHECK:     ^^^^ type 'Bar' does not provide required interface member 'getValue'
{
}
