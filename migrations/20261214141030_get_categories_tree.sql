CREATE OR REPLACE FUNCTION public.get_categories_tree(
    p_parent_id UUID DEFAULT NULL
)
RETURNS JSONB
LANGUAGE SQL
STABLE
SECURITY INVOKER
SET search_path = ''
AS $$
    SELECT COALESCE(
        jsonb_agg(
            (
                jsonb_build_object(
                    'id', c.id,
                    'slug', c.slug,
                    'name', c.name,
                    'product_count', c.product_count
                )
                ||
                CASE
                    WHEN EXISTS (
                        SELECT 1
                        FROM public.categories child
                        WHERE child.parent_id = c.id
                          AND child.active = TRUE
                    )
                    THEN jsonb_build_object(
                        'children',
                        public.get_categories_tree(c.id)
                    )
                    ELSE '{}'::jsonb
                END
            )
            ORDER BY c.position, c.name
        ),
        '[]'::jsonb
    )
    FROM public.categories c
    WHERE c.parent_id IS NOT DISTINCT FROM p_parent_id
      AND c.active = TRUE;
$$;

-- Autoriser les utilisateurs publics et authentifiés à appeler la fonction
GRANT EXECUTE ON FUNCTION public.get_categories_tree(UUID)
TO anon, authenticated;