// An empty declaration (a stray `;`) inside an interface body is not an interface
// requirement, so a conforming type does not need to provide a member for it.

//TEST:COMPARE_COMPUTE(filecheck-buffer=CHECK):-cpu -shaderobj -output-using-type
//TEST:COMPARE_COMPUTE(filecheck-buffer=CHECK):-vk -shaderobj -output-using-type

interface IFoo
{
    property int X { get; };
    int getValue();;
    ;
    __generic<T> ;
}

interface IEmpty
{
    ;
}

interface IBase
{
    ;
    int getBase();
}

interface IDerived : IBase
{
    ;;
    int getDerived();
}

interface IGen<T>
{
    T get();
    ;
}

struct Foo : IFoo
{
    int value;
    property int X
    {
        get { return 1; }
    }
    int getValue() { return value; }
}

struct Empty : IEmpty
{
}

struct Derived : IDerived
{
    int getBase() { return 10; }
    int getDerived() { return 20; }
}

struct Gen : IGen<int>
{
    int get() { return 100; }
}

int useFoo<T : IFoo>(T t)
{
    return t.getValue() + t.X;
}

int useEmpty<T : IEmpty>(T t)
{
    return 4;
}

int useDerived<T : IDerived>(T t)
{
    return t.getBase() + t.getDerived();
}

int useGen<T : IGen<int>>(T t)
{
    return t.get();
}

//TEST_INPUT: type_conformance Foo:IFoo = 0
//TEST_INPUT: set output = out ubuffer(data=[0 0 0 0 0], stride=4)
RWStructuredBuffer<int> output;

[shader("compute")]
[numthreads(1, 1, 1)]
void computeMain()
{
    Foo foo = { 2 };
    Empty empty;
    Derived derived;
    Gen gen;

    // CHECK: 3
    output[0] = useFoo(foo);
    // CHECK: 4
    output[1] = useEmpty(empty);
    // CHECK: 30
    output[2] = useDerived(derived);
    // CHECK: 100
    output[3] = useGen(gen);

    // Dynamic dispatch goes through the witness table, whose entries must match the requirements
    // that IR lowering lays out for `IFoo`.
    // CHECK: 8
    output[4] = createDynamicObject<IFoo>(0u, 7).getValue() + createDynamicObject<IFoo>(0u, 7).X;
}
