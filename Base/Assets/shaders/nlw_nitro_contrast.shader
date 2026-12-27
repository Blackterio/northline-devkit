import sbox.post.v1;

public struct NLWNitroContrast : IPostProcess
{
	float Strength;
	float Rush;
	float Kick;
	float FocusX;
	float FocusY;
	float FrameAspect;
	float4 BodyFrame;
	float GrainFrame;

	public float4 Shade( PostInput i )
	{
		float4 source = i.Scene( i.Uv );
		float2 radial = i.Uv - float2( FocusX, FocusY );
		float2 frame = i.Uv * 2.0 - 1.0;
		float radius = dot( frame, frame );
		float edges = smoothstep( 0.11, 1.35, radius );

		// The projected half-extents already include the viewport aspect. Feather
		// an ellipse around the car independently of the direction of travel.
		float mask = 1.0;
		if ( BodyFrame.z > 0.0 )
		{
			float2 bodyUv = (i.Uv - BodyFrame.xy) / BodyFrame.zw;
			mask = smoothstep( 0.95, 2.0, length( bodyUv ) );
		}
		float foreground = smoothstep( 0.48, 0.98, i.Uv.y );
		float field = length( radial * float2( FrameAspect, 1.0 ) );
		float exposure = smoothstep( 0.09, 0.60, field + 0.22 * foreground );
		float motion = Rush * exposure;
		float weight = motion * mask;
		float3 color = source.rgb;
		float3 lumaWeights = float3( 0.2126, 0.7152, 0.0722 );
		float3 q = frac( float3( floor( i.Position.xy ), GrainFrame ) * float3( 0.1031, 0.11369, 0.13787 ) );
		q += dot( q, q.yzx + 33.33 );
		float grain = frac( (q.x + q.y) * q.z ) - 0.5;

		if ( weight > 0.002 )
		{
			// A tapered shutter with a small transverse spread softens the roadside.
			// All three channels share the taps, with red shifted inward and cyan outward.
			float2 stepUv = radial * weight * (0.023 + 0.004 * foreground + 0.005 * Kick);
			float2 across = float2( -radial.y / FrameAspect, radial.x * FrameAspect ) * (0.0015 * weight);
			float3 trail = float3( 0.0, 0.0, 0.0 );
			float3 total = trail;
			float3 glare = trail;
			for ( int k = 0; k < 21; ++k )
			{
				float d = float(k) - 5.0 + grain * 0.55;
				float2 uv = i.Uv - stepUv * d + across * (frac( float(k) * 0.618034 ) * 2.0 - 1.0);
				float3 tap = i.SceneColor( saturate( uv ) );
				float3 offset = (d - float3( 2.6, 3.0, 3.4 )) * 0.069;
				float3 w = saturate( 1.0 - abs( offset ) );
				w *= saturate( 1.0 - 80.0 * length( uv - saturate( uv ) ) );
				trail += tap * w;
				total += w;
				float brightness = max( tap.r, max( tap.g, tap.b ) );
				glare += tap * w * smoothstep( 0.40, 0.92, brightness );
			}
			float3 blurred = trail / max( total, 0.001 );
			float2 split = radial * (0.006 * weight);
			float3 fringe = float3( i.SceneColor( saturate( i.Uv + split ) ).r, i.SceneColor( saturate( i.Uv - split ) ).gb );
			blurred = lerp( blurred, fringe, 0.075 );
			// Limit the boost before masking so nitro cannot clip the soft transition.
			color = lerp( color, blurred, saturate( motion * 1.48 ) * mask );
			color += (glare / max( total, 0.001 )) * (weight * 0.62) * saturate( 1.0 - color );
		}

		// A smooth S-curve keeps black and white fixed. Increase chroma without
		// crushing the shadows on dark roads or clipping headlight highlights.
		float luma = saturate( dot( color, lumaWeights ) );
		float3 headroom = saturate( 1.0 - color );
		color += (color - luma) * (0.38 * Strength) * headroom;
		color *= 1.0 + Strength * (1.08 * (luma - 0.29) + 0.085 * Kick) * headroom;
		color *= 1.0 - 0.085 * Strength * edges * (1.0 - luma);
		color += grain * 0.009 * edges * Strength * sqrt( luma );
		return float4( max( color, 0.0 ), source.a );
	}
}
