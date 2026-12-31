import cadical;
import core.stdc.stdio : printf;

enum A = 1, B = 2, C = 3;

void main()
{
    auto solver = ccadical_init();
    scope(exit) ccadical_release(solver);
    ccadical_set_option(solver, "quiet", 1);

    void addClause(const int[] lits...)
    {
        foreach (lit; lits)
            ccadical_add(solver, lit);
        ccadical_add(solver, 0);
    }

    addClause(A, B);     // A or B
    addClause(-A, C);    // A implies C
    addClause(-B, -C);   // not both B and C

    // 10 means satisfiable
    while (ccadical_solve(solver) == 10)
    {
        int[3] block;
        foreach (i, v; [A, B, C])
        {
            const isTrue = ccadical_val(solver, v) > 0;
            printf("%c=%d ", 'A' + v - 1, cast(int) isTrue);
            block[i] = isTrue ? -v : v;
        }
        printf("\n");
        addClause(block[]);   // rule out this solution
    }
}