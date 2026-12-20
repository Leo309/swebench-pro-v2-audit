<?php

class Foo
{
    protected const
        FOO = 'Bar',
        BAR = 'Foo';

    public
        $a,
        $b;

    public function __construct(
        private int $x,
    ) {
    }
}

interface I
{
    const
        A = 1,
        B = [
            1,
            2,
        ];
}

const
    G = 1,
    H = 2;
