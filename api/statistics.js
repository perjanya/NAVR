// Example API endpoint: /api/statistics
// This serverless function returns registry statistics

import { sql } from '@vercel/postgres';

export default async function handler(req, res) {
  // Only allow GET requests
  if (req.method !== 'GET') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  try {
    // Get total variations
    const variationsResult = await sql`
      SELECT COUNT(*) as total 
      FROM variations 
      WHERE is_published = true
    `;
    
    // Get total contributors
    const contributorsResult = await sql`
      SELECT COUNT(DISTINCT contributor_id) as total 
      FROM variations 
      WHERE is_published = true
    `;
    
    // Get total institutions
    const institutionsResult = await sql`
      SELECT COUNT(DISTINCT institution) as total 
      FROM contributors
    `;
    
    // Get variations by region
    const regionStats = await sql`
      SELECT 
        ar.region_name,
        COUNT(v.variation_id) as count
      FROM anatomical_regions ar
      LEFT JOIN variations v ON ar.region_id = v.region_id AND v.is_published = true
      GROUP BY ar.region_id, ar.region_name
      ORDER BY count DESC
    `;

    // Return statistics
    res.status(200).json({
      success: true,
      data: {
        totalVariations: variationsResult.rows[0]?.total || 0,
        totalContributors: contributorsResult.rows[0]?.total || 0,
        totalInstitutions: institutionsResult.rows[0]?.total || 0,
        regionDistribution: regionStats.rows
      },
      timestamp: new Date().toISOString()
    });

  } catch (error) {
    console.error('Database error:', error);
    res.status(500).json({ 
      success: false, 
      error: 'Failed to fetch statistics' 
    });
  }
}
