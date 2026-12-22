import sbox.post.v1;

public struct NLWNitroContrast : IPostProcess
{
	float Strength;
	float Rush;
	float Kick;
	float FocusX;
	float FocusY;
	float FrameAspect;
	float CarSize;
	float GrainFrame;

	public float4 Shade( PostInput i )
	{
		float4 source = i.Scene( i.Uv );
		float2 radial = i.Uv - float2( FocusX, FocusY );
		float2 frame = i.Uv * 2.0 - 1.0;
		float radius = dot( frame, frame );
		float edges = smoothstep( 0.11, 1.35, radius );

		// Track the heading separately from the chase framing. The car stays still
		// in screen space while the road on both sides runs past it.
		float2 subject = abs( i.Uv - float2( 0.5, 0.64 ) ) * float2( FrameAspect, 1.0 );
		float2 body = subject / (float2( 0.172, 0.142 ) * max( CarSize, 0.01 ));
		float mask = CarSize > 0.0 ? smoothstep( 0.83, 1.55, max( body.x, body.y ) ) : 1.0;
		float foreground = smoothstep( 0.48, 0.98, i.Uv.y );
		float field = length( radial * float2( FrameAspect, 1.0 ) );
		float exposure = smoothstep( 0.105, 0.76, field + 0.29 * foreground );
		float weight = Rush * mask * exposure;
		float3 color = source.rgb;
		float3 lumaWeights = float3( 0.2126, 0.7152, 0.0722 );
		float3 q = frac( float3( floor( i.Position.xy ), GrainFrame ) * float3( 0.1031, 0.11369, 0.13787 ) );
		q += dot( q, q.yzx + 33.33 );
		float grain = frac( (q.x + q.y) * q.z ) - 0.5;

		if ( weight > 0.002 )
		{
			// A tapered shutter with a small transverse spread softens the roadside.
			// All three channels share the taps, with red shifted inward and cyan outward.
			float2 stepUv = radial * weight * (0.0085 + 0.0035 * foreground + 0.0040 * Kick);
			float2 across = float2( -radial.y / FrameAspect, radial.x * FrameAspect ) * (0.0042 * weight);
			float3 trail = float3( 0.0, 0.0, 0.0 );
			float3 total = trail;
			float3 glare = trail;
			for ( int k = 0; k < 15; ++k )
			{
				float d = float(k) - 5.0 + grain * 0.82;
				float2 uv = i.Uv - stepUv * d + across * (frac( float(k) * 0.618034 ) * 2.0 - 1.0);
				float3 tap = i.SceneColor( saturate( uv ) );
				float3 offset = (d - float3( -0.75, 0.52, 0.88 )) * 0.132;
				float3 w = saturate( 1.0 - abs( offset ) );
				w *= w;
				trail += tap * w;
				total += w;
				float brightness = max( tap.r, max( tap.g, tap.b ) );
				glare += tap * smoothstep( 0.47, 0.97, brightness ) * (0.40 + 0.60 * saturate( d * 0.22 ));
			}
			float3 blurred = trail / total;
			float2 split = radial * (0.009 * weight);
			float3 fringe = float3( i.SceneColor( saturate( i.Uv + split ) ).r, i.SceneColor( saturate( i.Uv - split ) ).gb );
			blurred = lerp( blurred, fringe, 0.20 );
			color = lerp( color, blurred, saturate( weight * 1.42 ) );
			color += glare * (weight * 0.033) * saturate( 1.0 - color );
		}

		// Preserve sunset highlights, cool the shadows, and shade the outer lens.
		float luma = saturate( dot( color, lumaWeights ) );
		float3 cool = float3( 0.85, 1.035, 1.13 );
		float3 tint = lerp( cool, float3( 1.045, 1.015, 0.99 ), smoothstep( 0.10, 0.85, luma ) );
		color *= lerp( float3( 1.0, 1.0, 1.0 ), tint, Strength );
		color *= 1.0 + (0.52 * (luma - 0.24) * Strength + 0.21 * Kick) * (1.0 - luma);
		color *= 1.0 - Strength * (0.39 * edges + 0.19 * smoothstep( 0.72, 1.0, i.Uv.y )) * (1.0 - 0.38 * luma);
		color += grain * 0.015 * edges * Strength * sqrt( luma );
		return float4( max( color, 0.0 ), source.a );
	}
}
