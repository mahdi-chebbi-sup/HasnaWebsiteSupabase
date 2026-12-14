-- Table categories
CREATE TABLE public.categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    name VARCHAR(200) NOT NULL,
    slug VARCHAR(200),

    parent_id UUID REFERENCES public.categories(id) ON DELETE SET NULL,

    level INTEGER NOT NULL DEFAULT 0,
    product_count INTEGER NOT NULL DEFAULT 0,

    description VARCHAR(1000),
    image_url TEXT,
    icon_name TEXT,
    featured BOOLEAN NOT NULL DEFAULT FALSE,

    meta_title VARCHAR(120),
    meta_description VARCHAR(300),

    position INTEGER NOT NULL DEFAULT 1,
    active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    id_parashop TEXT
);

-- Index sur slug
CREATE INDEX idx_categories_slug
ON public.categories(slug);

-- Index sur parent_id pour faciliter les recherches hiérarchiques
CREATE INDEX idx_categories_parent_id
ON public.categories(parent_id);

-- Mise à jour automatique de updated_at
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

CREATE TRIGGER set_categories_updated_at
BEFORE UPDATE ON public.categories
FOR EACH ROW
EXECUTE FUNCTION public.set_updated_at();
