-- GIN indexes on tags
CREATE INDEX IF NOT EXISTS idx_nodes_tags ON nodes USING GIN (tags);
CREATE INDEX IF NOT EXISTS idx_ways_tags ON ways USING GIN (tags);
CREATE INDEX IF NOT EXISTS idx_relations_tags ON relations USING GIN (tags);

-- Spatial indexes on geom
CREATE INDEX IF NOT EXISTS idx_nodes_geom ON nodes USING GIST (geom);
CREATE INDEX IF NOT EXISTS idx_ways_geom ON ways USING GIST (geom);
CREATE INDEX IF NOT EXISTS idx_relations_geom ON relations USING GIST (geom);

-- Create unified view
CREATE OR REPLACE VIEW public.germany AS
SELECT nodes.node_id,
    nodes.tags,
    nodes.geom,
    'node'::text AS primitive_type
FROM nodes
UNION ALL
SELECT relations.relation_id AS node_id,
    relations.tags,
    relations.geom,
    'relation'::text AS primitive_type
FROM relations
UNION ALL
SELECT ways.way_id AS node_id,
    ways.tags,
    ways.geom,
    'way'::text AS primitive_type
FROM ways;

-- Update query planner statistics
ANALYZE nodes;
ANALYZE ways;
ANALYZE relations;
