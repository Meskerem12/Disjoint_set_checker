; ----------------------------------------------------------------
; SECTION 1: CORE HELPERS
; ----------------------------------------------------------------

(= (is_member $arr $target)
    (if (== $arr ())
        False
        (let ($head $tail) (decons-atom $arr)
            (if (== $head $target)
                True
                (is_member $tail $target)
            )
        )
    )
)

(= (my_append $a $b)
    (if (== $a ())
        $b
        (let ($head $tail) (decons-atom $a)
            (cons-atom $head (my_append $tail $b))
        )
    )
)

(= (has_common $a $b)
    (if (== $a ())
        False
        (let ($head $tail) (decons-atom $a)
            (if (is_member $b $head)
                True
                (has_common $tail $b)
            )
        )
    )
)

(= (count $lst)
    (if (== $lst ())
        0
        (let ($head $tail) (decons-atom $lst)
            (+ 1 (count $tail))
        )
    )
)


; ----------------------------------------------------------------
; SECTION 2: NUMERIC DISJOINT CHECKER
; ----------------------------------------------------------------

(= (get_num_neighbors $node $collection $visited)
    (if (== $collection ())
        ()
        (let ($head $tail) (decons-atom $collection)
            (if (and (has_common $node $head)
                     (not (is_member $visited $head)))
                (cons-atom $head (get_num_neighbors $node $tail $visited))
                (get_num_neighbors $node $tail $visited)
            )
        )
    )
)

(= (bfs_num $queue $visited $all)
    (if (== $queue ())
        $visited
        (let ($current $rest_queue) (decons-atom $queue)
            (let $new_visited (cons-atom $current $visited)
                (let $neighbors (get_num_neighbors $current $all $new_visited)
                    (bfs_num (my_append $rest_queue $neighbors)
                             $new_visited
                             $all)
                )
            )
        )
    )
)

(= (is_disjoint $collection)
    (if (== $collection ())
        False
        (let ($first $rest) (decons-atom $collection)
            (let $visited (bfs_num ($first) () $collection)
                (if (== (count $visited) (count $collection))
                    False
                    True
                )
            )
        )
    )
)


; ================================================================
; SECTION 3: BONUS — DISJOINT CONJUNCTION CHECKER
; ================================================================

(= (get_var $conjunct)
    (let ($var $rest) (decons-atom $conjunct)
        $var
    )
)

(= (get_vars $conjunct_tuple)
    (if (== $conjunct_tuple ())
        ()
        (let ($head $tail) (decons-atom $conjunct_tuple)
            (cons-atom (get_var $head) (get_vars $tail))
        )
    )
)

; Collect vars from ALL groups into one flat list
(= (all_vars $collection)
    (if (== $collection ())
        ()
        (let ($head $tail) (decons-atom $collection)
            (my_append (get_vars $head) (all_vars $tail))
        )
    )
)

; Get all vars connected to any var in $seeds across $collection
; BFS over variable names — pure flat string comparison
(= (get_var_neighbors $seeds $collection $visited_vars)
    (if (== $collection ())
        ()
        (let ($head $tail) (decons-atom $collection)
            (let $group_vars (get_vars $head)
                (if (and (has_common $seeds $group_vars)
                         (not (has_common $visited_vars $group_vars)))
                    (my_append $group_vars
                        (get_var_neighbors $seeds $tail
                            (my_append $visited_vars $group_vars)))
                    (get_var_neighbors $seeds $tail $visited_vars)
                )
            )
        )
    )
)

; BFS over variable names starting from $seed_vars
(= (bfs_vars $queue $visited $all)
    (if (== $queue ())
        $visited
        (let ($cur $rest) (decons-atom $queue)
            (if (is_member $visited $cur)
                (bfs_vars $rest $visited $all)
                (let $new_visited (cons-atom $cur $visited)
                    (let $neighbors (get_var_neighbors ($cur) $all $new_visited)
                        (bfs_vars (my_append $rest $neighbors)
                                  $new_visited
                                  $all)
                    )
                )
            )
        )
    )
)

; Count how many groups have at least one var in $visited_vars
(= (count_reachable $collection $visited_vars)
    (if (== $collection ())
        0
        (let ($head $tail) (decons-atom $collection)
            (if (has_common (get_vars $head) $visited_vars)
                (+ 1 (count_reachable $tail $visited_vars))
                (count_reachable $tail $visited_vars)
            )
        )
    )
)

; Main conjunct disjoint checker
(= (is_disjoint_conj $collection)
    (if (== $collection ())
        False
        (let ($first $rest) (decons-atom $collection)
            (let $seed_vars (get_vars $first)
                (let $visited_vars (bfs_vars $seed_vars () $collection)
                    (if (== (count_reachable $collection $visited_vars)
                            (count $collection))
                        False
                        True
                    )
                )
            )
        )
    )
)


; ================================================================
; TESTS — NUMERIC
; ================================================================

!(is_disjoint ((2 3 4) (1 2) (11 12 13 14) (2 1 5) (5 6 7)))  ; → True
!(is_disjoint ((1 2) (2 3) (3 4)))                              ; → False
!(is_disjoint ((1 2) (2 3) (10 11) (11 12)))                   ; → True
!(is_disjoint ((1 2 3)))                                        ; → False
!(is_disjoint ((1 2) (2 3) (3 4) (4 5) (11 9 6 7)))                ; → True


; ================================================================
; TESTS — BONUS CONJUNCT
; ================================================================

; Color/Shape group isolated → True
!(is_disjoint_conj
    (
        ((Age 25) (State NY))
        ((Age 30) (City LA))
        ((Color Red) (Shape Circle))
    )
)

; Circular chain Age→State→City→Age → all connected → False
!(is_disjoint_conj
    (
        ((Age 25) (State NY))
        ((State TX) (City LA))
        ((City SF) (Age 40))
    )
)