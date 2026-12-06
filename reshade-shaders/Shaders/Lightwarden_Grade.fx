// Lightwarden Grade, from Lightwarden 1.207.0: https://github.com/hbyunjoe/FFXIV-Lightwarden
// Copyright (c) 2026 hbyunjoe. All rights reserved, except the third-party parts under the licences
// in the licenses folder. See LICENSE.md in the package.




















































#include "ReShade.fxh"

uniform float4 LWC_Hdr < source = "lightwarden_hdr"; > = float4(0.0, 203.0, 510.0, 0.0);


uniform float LWC_HdrPic < source = "lightwarden_hdr_pic"; > = 1.0;
uniform float LWC_BbBits < source = "lightwarden_bb_bits"; > = 0.0;
bool LwcHdr() { return LWC_Hdr.x > 0.5 && LWC_HdrPic > 0.5; }
float LwcPeak() { return max(LWC_Hdr.z, 1.0); }
float LwcPeakOverPaper() { return LwcHdr() ? max(LWC_Hdr.z / max(LWC_Hdr.y, 1.0), 1.0) : 1.0; }

float3 LwcPQ(float3 nits) { const float3 p = pow(max(nits, 0.0) / 10000.0, 0.1593017578125); return pow((0.8359375 + 18.8515625 * p) / (1.0 + 18.6875 * p), 78.84375); }
float3 LwcPQInv(float3 e) { const float3 p = pow(saturate(e), 1.0 / 78.84375); return 10000.0 * pow(max(p - 0.8359375, 0.0) / (18.8515625 - 18.6875 * p), 1.0 / 0.1593017578125); }


float3 LwcPicToLight(float3 c)
{
	c = saturate(c);
	[branch] if (LwcHdr())
	{
		const float peak = LwcPeak();
		const float3 rel = LWC_Hdr.w > 0.5 ? LwcPQInv(c * LwcPQ(peak).x) / peak : pow(c, 2.2);
		return rel * LwcPeakOverPaper();
	}
	return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4);
}
float3 LwcLightToPic(float3 l)
{
	[branch] if (LwcHdr())
	{
		const float peak = LwcPeak();
		const float3 rel = saturate(max(l, 0.0) / LwcPeakOverPaper());
		return LWC_Hdr.w > 0.5 ? saturate(LwcPQ(rel * peak) / LwcPQ(peak).x) : pow(rel, 1.0 / 2.2);
	}
	l = saturate(l);
	return l <= 0.0031308 ? l * 12.92 : 1.055 * pow(l, 1.0 / 2.4) - 0.055;
}
#ifndef BUFFER_COLOR_BIT_DEPTH
	#define BUFFER_COLOR_BIT_DEPTH 8
#endif
float LwcDitherStep()
{
	if (LWC_BbBits > 0.5) return LWC_BbBits > 9.5 ? 1.0 / 1023.0 : 1.0 / 255.0;
	return BUFFER_COLOR_BIT_DEPTH == 10 ? 1.0 / 1023.0 : 1.0 / 255.0;
}


#ifndef LWG_LUT_PNG
	#define LWG_LUT_PNG 0
#endif
#ifndef LWG_LUT_FILE
	#define LWG_LUT_FILE "Lightwarden_LUT.png"
#endif
#ifndef LWG_LUT_SIZE
	#define LWG_LUT_SIZE 32
#endif


uniform float GrContrast < ui_type = "slider"; ui_min = -100.0; ui_max = 100.0; ui_step = 1.0; ui_category = "Basic"; ui_label = "Contrast";
	ui_tooltip = "An S-curve round middle grey: above 0 more contrast, below 0 flatter."; > = 30.0;
uniform float GrWhites < ui_type = "slider"; ui_min = -100.0; ui_max = 100.0; ui_step = 1.0; ui_category = "Basic"; ui_label = "Whites";
	ui_tooltip = "The top of the range: above 0 the brightest tones go to (and past) white, below 0 they stay below it."; > = 0.0;
uniform float GrBlacks < ui_type = "slider"; ui_min = -100.0; ui_max = 100.0; ui_step = 1.0; ui_category = "Basic"; ui_label = "Blacks";
	ui_tooltip = "The bottom of the range: below 0 the darkest tones go to (and past) black, above 0 they lift (a faded look)."; > = 0.0;
uniform float GrTexture < ui_type = "slider"; ui_min = -100.0; ui_max = 100.0; ui_step = 1.0; ui_category = "Basic"; ui_label = "Texture";
	ui_tooltip = "Fine detail (skin, fabric, foliage): above 0 crisper, below 0 smoother."; > = 0.0;
uniform float GrClarity < ui_type = "slider"; ui_min = -100.0; ui_max = 100.0; ui_step = 1.0; ui_category = "Basic"; ui_label = "Clarity";
	ui_tooltip = "Mid-scale local contrast, mostly in the midtones: above 0 punchier, below 0 softer and dreamier."; > = 50.0;
uniform float GrVibrance < ui_type = "slider"; ui_min = -100.0; ui_max = 100.0; ui_step = 1.0; ui_category = "Basic"; ui_label = "Vibrance";
	ui_tooltip = "Saturation where colours are muted, less where they're already strong, and gentle on skin."; > = 11.0;
uniform float GrSaturation < ui_type = "slider"; ui_min = -100.0; ui_max = 100.0; ui_step = 1.0; ui_category = "Basic"; ui_label = "Saturation";
	ui_tooltip = "All colours alike: -100 black and white."; > = 0.0;


uniform float GrCurveHigh < ui_type = "slider"; ui_min = -100.0; ui_max = 100.0; ui_step = 1.0; ui_category = "Tone curve"; ui_category_closed = true; ui_label = "Highlights"; > = 0.0;
uniform float GrCurveLight < ui_type = "slider"; ui_min = -100.0; ui_max = 100.0; ui_step = 1.0; ui_category = "Tone curve"; ui_label = "Lights"; > = 0.0;
uniform float GrCurveDark < ui_type = "slider"; ui_min = -100.0; ui_max = 100.0; ui_step = 1.0; ui_category = "Tone curve"; ui_label = "Darks"; > = 0.0;
uniform float GrCurveShadow < ui_type = "slider"; ui_min = -100.0; ui_max = 100.0; ui_step = 1.0; ui_category = "Tone curve"; ui_label = "Shadows"; > = 0.0;
uniform float3 GrCurveSplit < ui_type = "slider"; ui_min = 5.0; ui_max = 95.0; ui_step = 1.0; ui_category = "Tone curve"; ui_label = "Region splits (%)";
	ui_tooltip = "Where shadows | darks | lights | highlights meet."; > = float3(25.0, 50.0, 75.0);

uniform float GrPt0 < ui_type = "slider"; ui_min = 0.0; ui_max = 100.0; ui_step = 0.5; ui_category = "Point curve"; ui_category_closed = true; ui_label = "At 0 %";
	ui_tooltip = "The output where the input is 0 % (the black point: above 0 a faded black)."; > = 0.0;
uniform float GrPt1 < ui_type = "slider"; ui_min = 0.0; ui_max = 100.0; ui_step = 0.5; ui_category = "Point curve"; ui_label = "At 25 %"; > = 25.0;
uniform float GrPt2 < ui_type = "slider"; ui_min = 0.0; ui_max = 100.0; ui_step = 0.5; ui_category = "Point curve"; ui_label = "At 50 %"; > = 50.0;
uniform float GrPt3 < ui_type = "slider"; ui_min = 0.0; ui_max = 100.0; ui_step = 0.5; ui_category = "Point curve"; ui_label = "At 75 %"; > = 75.0;
uniform float GrPt4 < ui_type = "slider"; ui_min = 0.0; ui_max = 100.0; ui_step = 0.5; ui_category = "Point curve"; ui_label = "At 100 %";
	ui_tooltip = "The output where the input is 100 % (the white point)."; > = 100.0;
uniform float3 GrPtR < ui_type = "slider"; ui_min = 0.0; ui_max = 100.0; ui_step = 0.5; ui_category = "Point curve"; ui_label = "Red at 25 / 50 / 75 %"; > = float3(25.0, 50.0, 75.0);
uniform float3 GrPtG < ui_type = "slider"; ui_min = 0.0; ui_max = 100.0; ui_step = 0.5; ui_category = "Point curve"; ui_label = "Green at 25 / 50 / 75 %"; > = float3(25.0, 50.0, 75.0);
uniform float3 GrPtB < ui_type = "slider"; ui_min = 0.0; ui_max = 100.0; ui_step = 0.5; ui_category = "Point curve"; ui_label = "Blue at 25 / 50 / 75 %"; > = float3(25.0, 50.0, 75.0);
uniform float3 GrPtEnds < ui_type = "slider"; ui_min = 0.0; ui_max = 100.0; ui_step = 0.5; ui_category = "Point curve"; ui_label = "Red, green, blue at 0 %";
	ui_tooltip = "Each channel's black point (a tinted black: lifting blue gives blue shadows)."; > = float3(0.0, 0.0, 0.0);
uniform float3 GrPtTops < ui_type = "slider"; ui_min = 0.0; ui_max = 100.0; ui_step = 0.5; ui_category = "Point curve"; ui_label = "Red, green, blue at 100 %";
	ui_tooltip = "Each channel's white point (a tinted white)."; > = float3(100.0, 100.0, 100.0);


#define LWG_MIX(n, cat, lab) uniform float n < ui_type = "slider"; ui_min = -100.0; ui_max = 100.0; ui_step = 1.0; ui_category = cat; ui_category_closed = true; ui_label = lab; > = 0.0;

#define LWG_MIX_D(n, cat, lab, defv) uniform float n < ui_type = "slider"; ui_min = -100.0; ui_max = 100.0; ui_step = 1.0; ui_category = cat; ui_category_closed = true; ui_label = lab; > = defv;
LWG_MIX(MixHueR, "Colour mixer: hue", "Red") LWG_MIX(MixHueO, "Colour mixer: hue", "Orange") LWG_MIX(MixHueY, "Colour mixer: hue", "Yellow")
LWG_MIX(MixHueG, "Colour mixer: hue", "Green") LWG_MIX(MixHueA, "Colour mixer: hue", "Aqua") LWG_MIX(MixHueB, "Colour mixer: hue", "Blue")
LWG_MIX(MixHueP, "Colour mixer: hue", "Purple") LWG_MIX(MixHueM, "Colour mixer: hue", "Magenta")
LWG_MIX(MixSatR, "Colour mixer: saturation", "Red") LWG_MIX(MixSatO, "Colour mixer: saturation", "Orange") LWG_MIX_D(MixSatY, "Colour mixer: saturation", "Yellow", -10.0)
LWG_MIX_D(MixSatG, "Colour mixer: saturation", "Green", -9.0) LWG_MIX(MixSatA, "Colour mixer: saturation", "Aqua") LWG_MIX(MixSatB, "Colour mixer: saturation", "Blue")
LWG_MIX(MixSatP, "Colour mixer: saturation", "Purple") LWG_MIX(MixSatM, "Colour mixer: saturation", "Magenta")
LWG_MIX(MixLumR, "Colour mixer: luminance", "Red") LWG_MIX(MixLumO, "Colour mixer: luminance", "Orange") LWG_MIX(MixLumY, "Colour mixer: luminance", "Yellow")
LWG_MIX(MixLumG, "Colour mixer: luminance", "Green") LWG_MIX(MixLumA, "Colour mixer: luminance", "Aqua") LWG_MIX(MixLumB, "Colour mixer: luminance", "Blue")
LWG_MIX(MixLumP, "Colour mixer: luminance", "Purple") LWG_MIX(MixLumM, "Colour mixer: luminance", "Magenta")


#define LWG_WHEEL(n, lab) \
	uniform float n##Hue < ui_type = "slider"; ui_min = 0.0; ui_max = 360.0; ui_step = 1.0; ui_category = "Colour grading"; ui_category_closed = true; ui_label = lab " hue"; \
		ui_tooltip = "0 red, 60 yellow, 120 green, 180 cyan, 240 blue, 300 magenta."; > = 0.0; \
	uniform float n##Sat < ui_type = "slider"; ui_min = 0.0; ui_max = 100.0; ui_step = 1.0; ui_category = "Colour grading"; ui_label = lab " saturation"; > = 0.0; \
	uniform float n##Lum < ui_type = "slider"; ui_min = -100.0; ui_max = 100.0; ui_step = 1.0; ui_category = "Colour grading"; ui_label = lab " luminance"; > = 0.0;
LWG_WHEEL(WhShadow, "Shadows")
LWG_WHEEL(WhMid, "Midtones")
LWG_WHEEL(WhHigh, "Highlights")
LWG_WHEEL(WhGlobal, "Global")
uniform float WhBlend < ui_type = "slider"; ui_min = 0.0; ui_max = 100.0; ui_step = 1.0; ui_category = "Colour grading"; ui_label = "Blending";
	ui_tooltip = "How much the shadows, midtones and highlights ranges overlap."; > = 50.0;
uniform float WhBalance < ui_type = "slider"; ui_min = -100.0; ui_max = 100.0; ui_step = 1.0; ui_category = "Colour grading"; ui_label = "Balance";
	ui_tooltip = "Above 0 more of the picture counts as highlights, below 0 more as shadows."; > = 0.0;



uniform float LutBrowse < ui_type = "slider"; ui_min = 0.0; ui_max = 1.0; ui_step = 0.01; ui_category = "LUTs"; ui_category_closed = true; ui_label = "Browser LUT strength";
	ui_tooltip = "The LUT picked in the Lightwarden plugin's LUT browser (Grade tab). Its file is in the game folder's \"Lightwarden LUTs\"."; > = 1.0;
uniform int LutBrowseFile < hidden = true; noreset = true; ui_category = "LUTs"; ui_label = "The LUT browser's pick (set in the Lightwarden plugin)"; > = 0;
uniform float LutPng < ui_type = "slider"; ui_min = 0.0; ui_max = 1.0; ui_step = 0.01; ui_category = "LUTs"; ui_label = "PNG LUT strength";
	ui_tooltip = "The PNG strip LUT (set LWG_LUT_PNG to 1, and LWG_LUT_FILE / LWG_LUT_SIZE, in the preprocessor definitions)."; > = 1.0;
uniform float LutA < ui_type = "slider"; ui_min = 0.0; ui_max = 1.0; ui_step = 0.01; ui_category = "LUTs"; ui_label = "LUT A strength";
	ui_tooltip = "The .cube LUT the Lightwarden plugin loads as A (the Grade tab's LUT browser, the A button)."; > = 1.0;
uniform float LutB < ui_type = "slider"; ui_min = 0.0; ui_max = 1.0; ui_step = 0.01; ui_category = "LUTs"; ui_label = "LUT B strength"; > = 1.0;
uniform int LutOrder < ui_type = "combo"; ui_items = "After the grade\0Before the grade\0"; ui_category = "LUTs"; ui_label = "LUTs";
	ui_tooltip = "After the grade: your adjustments feed the LUT (as in a film emulation). Before it: the LUT is the starting look."; > = 0;


uniform int GrCompare < ui_type = "combo"; ui_items = "Off\0Split: before on the left\0Before\0"; ui_category = "View"; ui_category_closed = true; ui_label = "Compare"; > = 0;
uniform bool GrDither < ui_category = "View"; ui_label = "Dither";
	ui_tooltip = "A trace of noise before the picture goes back to 8 bits, so curves don't band in skies."; > = false;

uniform float4 LWG_CubeA < source = "lightwarden_lut_a"; >;
uniform float4 LWG_CubeB < source = "lightwarden_lut_b"; >;
uniform float4 LWG_Browse < source = "lightwarden_lut_browse"; >;
uniform uint LWG_Frame < source = "framecount"; >;


texture LWG_Curve { Width = 1024; Height = 2; Format = RGBA32F; };
sampler sLWG_Curve { Texture = LWG_Curve; MinFilter = LINEAR; MagFilter = LINEAR; AddressU = CLAMP; AddressV = CLAMP; };
sampler sLWG_CurveP { Texture = LWG_Curve; MinFilter = POINT; MagFilter = POINT; };

#define LWG_QW (BUFFER_WIDTH / 4)
#define LWG_QH (BUFFER_HEIGHT / 4)
#define LWG_HW (BUFFER_WIDTH / 2)
#define LWG_HH (BUFFER_HEIGHT / 2)
texture LWG_Q   { Width = LWG_QW; Height = LWG_QH; Format = RG32F; };
texture LWG_T1  { Width = LWG_QW; Height = LWG_QH; Format = RG32F; };
texture LWG_AB  { Width = LWG_QW; Height = LWG_QH; Format = RG32F; };
texture LWG_T2  { Width = LWG_QW; Height = LWG_QH; Format = RG32F; };
texture LWG_ABm { Width = LWG_QW; Height = LWG_QH; Format = RG32F; };
texture LWG_H   { Width = LWG_HW; Height = LWG_HH; Format = R32F; };
texture LWG_H2  { Width = LWG_HW; Height = LWG_HH; Format = R32F; };
texture LWG_Small { Width = LWG_HW; Height = LWG_HH; Format = R32F; };
sampler sLWG_Back { Texture = ReShade::BackBufferTex; MinFilter = LINEAR; MagFilter = LINEAR; AddressU = CLAMP; AddressV = CLAMP; };
sampler sLWG_Q   { Texture = LWG_Q;  MinFilter = POINT; MagFilter = POINT; AddressU = CLAMP; AddressV = CLAMP; };
sampler sLWG_T1  { Texture = LWG_T1; MinFilter = POINT; MagFilter = POINT; AddressU = CLAMP; AddressV = CLAMP; };
sampler sLWG_AB  { Texture = LWG_AB; MinFilter = POINT; MagFilter = POINT; AddressU = CLAMP; AddressV = CLAMP; };
sampler sLWG_T2  { Texture = LWG_T2; MinFilter = POINT; MagFilter = POINT; AddressU = CLAMP; AddressV = CLAMP; };
sampler sLWG_ABm { Texture = LWG_ABm; MinFilter = LINEAR; MagFilter = LINEAR; AddressU = CLAMP; AddressV = CLAMP; };

sampler sLWG_QL  { Texture = LWG_Q;  MinFilter = LINEAR; MagFilter = LINEAR; AddressU = CLAMP; AddressV = CLAMP; };
sampler sLWG_T1L { Texture = LWG_T1; MinFilter = LINEAR; MagFilter = LINEAR; AddressU = CLAMP; AddressV = CLAMP; };
sampler sLWG_ABL { Texture = LWG_AB; MinFilter = LINEAR; MagFilter = LINEAR; AddressU = CLAMP; AddressV = CLAMP; };
sampler sLWG_T2L { Texture = LWG_T2; MinFilter = LINEAR; MagFilter = LINEAR; AddressU = CLAMP; AddressV = CLAMP; };
sampler sLWG_H   { Texture = LWG_H;  MinFilter = POINT; MagFilter = POINT; AddressU = CLAMP; AddressV = CLAMP; };
sampler sLWG_H2  { Texture = LWG_H2; MinFilter = POINT; MagFilter = POINT; AddressU = CLAMP; AddressV = CLAMP; };
sampler sLWG_Small { Texture = LWG_Small; MinFilter = LINEAR; MagFilter = LINEAR; AddressU = CLAMP; AddressV = CLAMP; };

texture LWG_CubeTexA : LIGHTWARDEN_LUT_A;
texture LWG_CubeTexB : LIGHTWARDEN_LUT_B;
sampler sLWG_CubeA { Texture = LWG_CubeTexA; MinFilter = LINEAR; MagFilter = LINEAR; AddressU = CLAMP; AddressV = CLAMP; };
sampler sLWG_CubeB { Texture = LWG_CubeTexB; MinFilter = LINEAR; MagFilter = LINEAR; AddressU = CLAMP; AddressV = CLAMP; };
texture LWG_BrowseTex : LIGHTWARDEN_LUT_BROWSE;
sampler sLWG_Browse { Texture = LWG_BrowseTex; MinFilter = LINEAR; MagFilter = LINEAR; AddressU = CLAMP; AddressV = CLAMP; };
#if LWG_LUT_PNG
texture LWG_PngLut < source = LWG_LUT_FILE; > { Width = LWG_LUT_SIZE * LWG_LUT_SIZE; Height = LWG_LUT_SIZE; Format = RGBA8; };
sampler sLWG_PngLut { Texture = LWG_PngLut; MinFilter = LINEAR; MagFilter = LINEAR; AddressU = CLAMP; AddressV = CLAMP; };
#endif



float3 Lin(float3 c) { c = saturate(c); return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4); }
float3 Enc(float3 c) { c = saturate(c); return c <= 0.0031308 ? c * 12.92 : 1.055 * pow(c, 1.0 / 2.4) - 0.055; }
float LinF(float c) { c = saturate(c); return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4); }
float EncF(float c) { c = saturate(c); return c <= 0.0031308 ? c * 12.92 : 1.055 * pow(c, 1.0 / 2.4) - 0.055; }
float Lum(float3 c) { return dot(c, float3(0.2126, 0.7152, 0.0722)); }

float3 PicIn(float3 c) { return LwcHdr() ? LwcPicToLight(c) : Lin(c); }
float3 PicOut(float3 c) { return LwcHdr() ? LwcLightToPic(c) : Enc(c); }

bool ClarityOn() { return GrClarity != 0.0; }
bool DetailOn() { return GrTexture != 0.0 || GrClarity != 0.0; }


float3 Cbrt(float3 x) { return sign(x) * pow(abs(x), 1.0 / 3.0); }
float3 ToOklab(float3 c)
{
	const float3 lms = float3(dot(c, float3(0.4122214708, 0.5363325363, 0.0514459929)),
	                          dot(c, float3(0.2119034982, 0.6806995451, 0.1073969566)),
	                          dot(c, float3(0.0883024619, 0.2817188376, 0.6299787005)));
	const float3 l = Cbrt(lms);
	return float3(dot(l, float3(0.2104542553, 0.7936177850, -0.0040720468)),
	              dot(l, float3(1.9779984951, -2.4285922050, 0.4505937099)),
	              dot(l, float3(0.0259040371, 0.7827717662, -0.8086757660)));
}
float3 FromOklab(float3 lab)
{

	const float3 l = max(float3(dot(lab, float3(1.0, 0.3963377774, 0.2158037573)),
	                            dot(lab, float3(1.0, -0.1055613458, -0.0638541728)),
	                            dot(lab, float3(1.0, -0.0894841775, -1.2914855480))), 0.0);
	const float3 lms = l * l * l;
	return float3(dot(lms, float3(4.0767416621, -3.3077115913, 0.2309699292)),
	              dot(lms, float3(-1.2684380046, 2.6097574011, -0.3413193965)),
	              dot(lms, float3(-0.0041960863, -0.7034186147, 1.7076147010)));
}


float3 IntoRange(float3 c, float top)
{
	const float y = Lum(c);
	if (y <= 0.0) return 0.0;
	if (y >= top) return top;
	const float lo = min(c.r, min(c.g, c.b)), hi = max(c.r, max(c.g, c.b));
	float t = 1.0;
	if (lo < 0.0) t = min(t, y / (y - lo));
	if (hi > top) t = min(t, (top - y) / (hi - y));
	return clamp(y + (c - y) * t, 0.0, top);
}




float Curve5(float v, float y0, float y1, float y2, float y3, float y4)
{
	float y[5]; y[0] = y0; y[1] = y1; y[2] = y2; y[3] = y3; y[4] = y4;
	float d[4], m[5];
	[unroll] for (int k = 0; k < 4; ++k) d[k] = (y[k + 1] - y[k]) * 4.0;
	m[0] = d[0]; m[4] = d[3];
	[unroll] for (int k = 1; k < 4; ++k) m[k] = d[k - 1] * d[k] <= 0.0 ? 0.0 : 0.5 * (d[k - 1] + d[k]);
	[unroll] for (int k = 0; k < 4; ++k)
	{
		if (abs(d[k]) < 1e-6) { m[k] = 0.0; m[k + 1] = 0.0; }
		else
		{
			const float a = m[k] / d[k], b = m[k + 1] / d[k], s = a * a + b * b;
			if (s > 9.0) { const float t = 3.0 / sqrt(s); m[k] = t * a * d[k]; m[k + 1] = t * b * d[k]; }
		}
	}
	const float x = saturate(v) * 4.0;
	const int i = min(int(x), 3);
	const float t = x - i, t2 = t * t, t3 = t2 * t;
	return (2.0 * t3 - 3.0 * t2 + 1.0) * y[i] + (t3 - 2.0 * t2 + t) * 0.25 * m[i] + (-2.0 * t3 + 3.0 * t2) * y[i + 1] + (t3 - t2) * 0.25 * m[i + 1];
}


float Tone(float v)
{

	const float p = 0.4613, k = exp2(GrContrast * 0.008);
	v = v < p ? p * pow(max(v / p, 0.0), k) : 1.0 - (1.0 - p) * pow(max((1.0 - v) / (1.0 - p), 0.0), k);

	v += GrWhites * 0.0015 * smoothstep(0.4, 1.0, v);
	v += GrBlacks * 0.0012 * (1.0 - smoothstep(0.0, 0.5, v));

	const float3 s = clamp(GrCurveSplit * 0.01, 0.05, 0.95);
	const float s1 = s.x, s2 = max(s.y, s1 + 0.02), s3 = max(s.z, s2 + 0.02);
	const float4 c = float4(0.5 * s1, 0.5 * (s1 + s2), 0.5 * (s2 + s3), 0.5 * (s3 + 1.0));
	const float4 w = max(0.55 * float4(s1, s2 - s1, s3 - s2, 1.0 - s3), 0.04);
	const float4 amt = float4(GrCurveShadow, GrCurveDark, GrCurveLight, GrCurveHigh) * 0.0015;
	const float4 q = (v - c) / w;
	const float u = saturate(v);
	v += dot(amt, exp(-q * q)) * (1.0 - pow(abs(1.0 - 2.0 * u), 8.0));

	return Curve5(v, GrPt0 * 0.01, GrPt1 * 0.01, GrPt2 * 0.01, GrPt3 * 0.01, GrPt4 * 0.01);
}


float2 WheelTint(float hue, float sat)
{
	const float3 rgb = saturate(abs(frac(hue / 360.0 + float3(1.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0);
	const float2 ab = ToOklab(Lin(rgb)).yz;
	return length(ab) > 1e-6 ? normalize(ab) * sat * 0.0008 : 0.0;
}

float4 PS_Curve(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
	if (pos.y < 1.0)
	{
		const float v = (pos.x - 0.5) / 1023.0;
		const float3 r = float3(Curve5(v, GrPtEnds.r * 0.01, GrPtR.x * 0.01, GrPtR.y * 0.01, GrPtR.z * 0.01, GrPtTops.r * 0.01),
		                        Curve5(v, GrPtEnds.g * 0.01, GrPtG.x * 0.01, GrPtG.y * 0.01, GrPtG.z * 0.01, GrPtTops.g * 0.01),
		                        Curve5(v, GrPtEnds.b * 0.01, GrPtB.x * 0.01, GrPtB.y * 0.01, GrPtB.z * 0.01, GrPtTops.b * 0.01));
		return float4(r, Tone(v));
	}
	const int i = int(pos.x);
	if (i == 0) return float4(WheelTint(WhShadowHue, WhShadowSat), WheelTint(WhMidHue, WhMidSat));
	if (i == 1) return float4(WheelTint(WhHighHue, WhHighSat), WheelTint(WhGlobalHue, WhGlobalSat));
	return 0.0;
}

float ToneLut(float v) { return tex2Dlod(sLWG_Curve, float4((saturate(v) * 1023.0 + 0.5) / 1024.0, 0.25, 0, 0)).a; }
float3 ChannelLut(float3 v)
{
	v = (saturate(v) * 1023.0 + 0.5) / 1024.0;
	return float3(tex2Dlod(sLWG_Curve, float4(v.r, 0.25, 0, 0)).r, tex2Dlod(sLWG_Curve, float4(v.g, 0.25, 0, 0)).g,
	              tex2Dlod(sLWG_Curve, float4(v.b, 0.25, 0, 0)).b);
}



void PS_PLum(float4 pos : SV_Position, float2 uv : TEXCOORD, out float2 o0 : SV_Target0)
{
	if (!ClarityOn()) discard;
	const float2 t = BUFFER_PIXEL_SIZE;
	float m1 = 0.0, m2 = 0.0;
	[unroll] for (int k = 0; k < 4; ++k)
	{
		const float2 o = float2((k & 1) != 0 ? 1.0 : -1.0, (k & 2) != 0 ? 1.0 : -1.0) * t;
		const float L = log2(max(Lum(PicIn(tex2Dlod(sLWG_Back, float4(uv + o, 0, 0)).rgb)), 1e-5));
		m1 += L; m2 += L * L;
	}
	m1 *= 0.25;
	o0 = float2(m1, m1 * m1);
}


float2 Blur(sampler s, float2 p, float2 axis)
{
	const int r = max(int(16.0 * (BUFFER_HEIGHT / 1440.0) + 0.5), 4);
	const float k = 2.0 / (r * r);
	const float2 texel = float2(1.0 / LWG_QW, 1.0 / LWG_QH);
	float2 acc = tex2Dlod(s, float4(p * texel, 0, 0)).xy;
	float wsum = 1.0;
	[loop] for (int i = 1; i <= r; i += 2)
	{
		const float wa = exp(-k * i * i), wb = i + 1 <= r ? exp(-k * (i + 1) * (i + 1)) : 0.0;
		const float off = i + wb / (wa + wb);
		acc += (tex2Dlod(s, float4((p + axis * off) * texel, 0, 0)).xy + tex2Dlod(s, float4((p - axis * off) * texel, 0, 0)).xy) * (wa + wb);
		wsum += 2.0 * (wa + wb);
	}
	return acc / wsum;
}
float4 PS_BlurH(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target { if (!ClarityOn()) discard; return float4(Blur(sLWG_QL, pos.xy, float2(1, 0)), 0, 0); }
float4 PS_BlurV(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
	if (!ClarityOn()) discard;
	const float2 m = Blur(sLWG_T1L, pos.xy, float2(0, 1));
	const float var = max(m.y - m.x * m.x, 0.0);
	const float a = var / (var + 0.25);
	return float4(a, m.x * (1.0 - a), 0, 0);
}
float4 PS_ABlurH(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target { if (!ClarityOn()) discard; return float4(Blur(sLWG_ABL, pos.xy, float2(1, 0)), 0, 0); }
float4 PS_ABlurV(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target { if (!ClarityOn()) discard; return float4(Blur(sLWG_T2L, pos.xy, float2(0, 1)), 0, 0); }
float PS_Half(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target { if (!DetailOn()) discard; return log2(max(Lum(PicIn(tex2Dlod(sLWG_Back, float4(uv, 0, 0)).rgb)), 1e-5)); }
float Small(sampler s, float2 p, float2 axis)
{
	float acc = 0.0, wsum = 0.0;
	[unroll] for (int i = -3; i <= 3; ++i)
	{
		const float w = exp(-0.5 * i * i / 1.44);
		acc += tex2Dfetch(s, clamp(int2(p + axis * i), 0, int2(LWG_HW - 1, LWG_HH - 1))).x * w;
		wsum += w;
	}
	return acc / wsum;
}
float PS_SmallH(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target { if (!DetailOn()) discard; return Small(sLWG_H, pos.xy, float2(1, 0)); }
float PS_SmallV(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target { if (!DetailOn()) discard; return Small(sLWG_H2, pos.xy, float2(0, 1)); }




float3 StripLut(sampler s, float3 e, float n)
{
	e = saturate(e) * (n - 1.0);
	const float b0 = floor(e.b), f = e.b - b0, b1 = min(b0 + 1.0, n - 1.0);
	const float2 inv = 1.0 / float2(n * n, n);
	const float3 c0 = tex2Dlod(s, float4((float2(b0 * n + e.r, e.g) + 0.5) * inv, 0, 0)).rgb;
	const float3 c1 = tex2Dlod(s, float4((float2(b1 * n + e.r, e.g) + 0.5) * inv, 0, 0)).rgb;
	return lerp(c0, c1, f);
}
float3 Luts(float3 c)
{
	float3 e = Enc(c);
	if (LutBrowse > 0.0 && LWG_Browse.x >= 2.0 && LWG_Browse.y < 0.5) e = lerp(e, saturate(StripLut(sLWG_Browse, e, LWG_Browse.x)), LutBrowse);
#if LWG_LUT_PNG
	if (LutPng > 0.0) e = lerp(e, StripLut(sLWG_PngLut, e, LWG_LUT_SIZE), LutPng);
#endif
	if (LutA > 0.0 && LWG_CubeA.x >= 2.0) e = lerp(e, saturate(StripLut(sLWG_CubeA, e, LWG_CubeA.x)), LutA);
	if (LutB > 0.0 && LWG_CubeB.x >= 2.0) e = lerp(e, saturate(StripLut(sLWG_CubeB, e, LWG_CubeB.x)), LutB);
	return Lin(e);
}

float3 LutsHdr(float3 c)
{
	[branch] if (!LwcHdr()) return Luts(c);
	const float m = max(max(c.r, max(c.g, c.b)), 1.0);
	return Luts(c / m) * m;
}

static const float kBand[9] = { 29.2, 52.8, 109.8, 142.5, 194.8, 264.1, 293.8, 328.4, 389.2 };

float4 PS_Grade(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
	const float4 src = tex2Dfetch(ReShade::BackBuffer, int2(pos.xy));
	const bool hdr = LwcHdr();
	const float top = LwcPeakOverPaper();
	const float3 c0 = PicIn(src.rgb);
	float3 c = c0;
	if (LutOrder == 1) c = LutsHdr(c);


	if (DetailOn())
	{

		const float L = log2(max(Lum(c0), 1e-5));
		const float Bs = tex2Dlod(sLWG_Small, float4(uv, 0, 0)).x;
		float dl = GrTexture * 0.006 * (L - Bs);
		[branch] if (ClarityOn())
		{
			const float2 ab = tex2Dlod(sLWG_ABm, float4(uv, 0, 0)).xy;
			const float B = ab.x * Bs + ab.y;
			const float mid = exp(-(B + 2.47) * (B + 2.47) / 6.25);
			dl += GrClarity * 0.016 * (Bs - B) * (0.5 + 0.5 * mid);
		}
		c *= exp2(clamp(dl, -2.0, 2.0));
	}




	{
		const float hi = max(c.r, max(c.g, c.b)), lo = min(c.r, min(c.g, c.b));
		const float t1 = LinF(ToneLut(1.0));
		const float vk = 1.0 - 128.0 / 1023.0, ak = LinF(vk);
		const float sw = max((t1 - LinF(ToneLut(vk))) / (1.0 - ak), 0.25);
		const float hi2 = hdr && hi > 1.0 ? t1 + sw * (hi - 1.0) : LinF(ToneLut(EncF(hi)));
		const float lo2 = hdr && lo > 1.0 ? t1 + sw * (lo - 1.0) : LinF(ToneLut(EncF(lo)));
		c = hi - lo > 1e-6 ? lo2 + (c - lo) * ((hi2 - lo2) / (hi - lo)) : hi2.xxx;
		const float3 cl = Lin(ChannelLut(Enc(c)));
		[branch] if (hdr && any(c > 1.0))
		{
			const float3 w1 = Lin(ChannelLut(float3(1.0, 1.0, 1.0)));
			const float3 cs = max((w1 - Lin(ChannelLut(vk.xxx))) / (1.0 - ak), 0.25);
			c = c > 1.0 ? w1 + cs * (c - 1.0) : cl;
		}
		else c = cl;
	}




	const float4 t0 = tex2Dfetch(sLWG_CurveP, int2(0, 1)), t1 = tex2Dfetch(sLWG_CurveP, int2(1, 1));
	const float idle = abs(MixHueR) + abs(MixHueO) + abs(MixHueY) + abs(MixHueG) + abs(MixHueA) + abs(MixHueB) + abs(MixHueP) + abs(MixHueM) +
	                   abs(MixSatR) + abs(MixSatO) + abs(MixSatY) + abs(MixSatG) + abs(MixSatA) + abs(MixSatB) + abs(MixSatP) + abs(MixSatM) +
	                   abs(MixLumR) + abs(MixLumO) + abs(MixLumY) + abs(MixLumG) + abs(MixLumA) + abs(MixLumB) + abs(MixLumP) + abs(MixLumM) +
	                   abs(GrVibrance) + abs(GrSaturation) + abs(WhShadowLum) + abs(WhMidLum) + abs(WhHighLum) + abs(WhGlobalLum) +
	                   dot(abs(t0), 1.0) + dot(abs(t1), 1.0);
	[branch] if (!(idle == 0.0))
	{
	float3 lab = ToOklab(c);
	float C = length(lab.yz);
	float h = C > 1e-6 ? degrees(atan2(lab.z, lab.y)) : 0.0;
	h = h < 0.0 ? h + 360.0 : h;
	{
		float3 band[8];
		band[0] = float3(MixHueR, MixSatR, MixLumR); band[1] = float3(MixHueO, MixSatO, MixLumO);
		band[2] = float3(MixHueY, MixSatY, MixLumY); band[3] = float3(MixHueG, MixSatG, MixLumG);
		band[4] = float3(MixHueA, MixSatA, MixLumA); band[5] = float3(MixHueB, MixSatB, MixLumB);
		band[6] = float3(MixHueP, MixSatP, MixLumP); band[7] = float3(MixHueM, MixSatM, MixLumM);
		const float hh = h < kBand[0] ? h + 360.0 : h;
		float3 adj = 0.0;
		[unroll] for (int i = 0; i < 8; ++i)
			if (hh >= kBand[i] && hh < kBand[i + 1])
				adj = lerp(band[i], band[(i + 1) % 8], smoothstep(0.0, 1.0, (hh - kBand[i]) / (kBand[i + 1] - kBand[i])));
		const float wc = smoothstep(0.0, 0.06, C);
		h += adj.x * 0.3 * wc;
		C *= max(1.0 + adj.y * 0.01, 0.0);
		lab.x *= exp2(adj.z * 0.0035 * wc);
	}
	{
		const float v = GrVibrance * 0.01;
		const float muted = 1.0 - smoothstep(0.0, 0.2, C);
		const float dh = (h - 52.0) / 25.0;
		const float skin = v > 0.0 ? 1.0 - 0.6 * exp(-dh * dh) : 1.0;
		C *= max(1.0 + v * (v > 0.0 ? muted * skin : 0.5 + 0.5 * muted), 0.0);
		C *= max(1.0 + GrSaturation * 0.01, 0.0);
	}
	lab.yz = C * float2(cos(radians(h)), sin(radians(h)));
	{
		const float p = 0.5 - 0.2 * WhBalance * 0.01;
		const float sg = lerp(0.04, 0.25, WhBlend * 0.01);
		const float ws = 1.0 - smoothstep(p - 0.2 - sg, p - 0.2 + sg, lab.x);
		const float wh = smoothstep(p + 0.2 - sg, p + 0.2 + sg, lab.x);
		const float wm = max(1.0 - ws - wh, 0.0);
		lab.yz += ws * t0.xy + wm * t0.zw + wh * t1.xy + t1.zw;
		lab.x = max(lab.x + 0.0012 * (ws * WhShadowLum + wm * WhMidLum + wh * WhHighLum + WhGlobalLum), 0.0);
	}
	c = IntoRange(FromOklab(lab), top);
	}

	if (LutOrder == 0) c = LutsHdr(c);
	float3 e = PicOut(c);
	if (GrDither)
	{
		const float n = frac(52.9829189 * frac(dot(pos.xy + float(LWG_Frame % 64u) * float2(5.588238, 8.2346), float2(0.06711056, 0.00583715))));
		e = saturate(e + (n - 0.5) * LwcDitherStep());
	}
	if (GrCompare == 2 || (GrCompare == 1 && pos.x < 0.5 * BUFFER_WIDTH)) e = src.rgb;
	if (GrCompare == 1 && abs(pos.x - 0.5 * BUFFER_WIDTH) < 1.0) e = 1.0;
	return float4(e, src.a);
}

technique Lightwarden_Grade <
	ui_label = "Lightwarden Grade";
	ui_tooltip = "Lightroom-style grading of the finished picture: contrast, whites and blacks, texture and clarity, vibrance and saturation,\n"
	             "tone curves, the colour mixer, colour grading and LUTs. Exposure, white balance, highlights, shadows and dehaze are in\n"
	             "Lightwarden Light (on the game's HDR light).";
>
{
	pass Curve  { VertexShader = PostProcessVS; PixelShader = PS_Curve; RenderTarget = LWG_Curve; }
	pass PLum   { VertexShader = PostProcessVS; PixelShader = PS_PLum; RenderTarget0 = LWG_Q; }
	pass BlurH  { VertexShader = PostProcessVS; PixelShader = PS_BlurH; RenderTarget = LWG_T1; }
	pass BlurV  { VertexShader = PostProcessVS; PixelShader = PS_BlurV; RenderTarget = LWG_AB; }
	pass ABlurH { VertexShader = PostProcessVS; PixelShader = PS_ABlurH; RenderTarget = LWG_T2; }
	pass ABlurV { VertexShader = PostProcessVS; PixelShader = PS_ABlurV; RenderTarget = LWG_ABm; }
	pass Half   { VertexShader = PostProcessVS; PixelShader = PS_Half; RenderTarget = LWG_H; }
	pass SmallH { VertexShader = PostProcessVS; PixelShader = PS_SmallH; RenderTarget = LWG_H2; }
	pass SmallV { VertexShader = PostProcessVS; PixelShader = PS_SmallV; RenderTarget = LWG_Small; }
	pass Grade  { VertexShader = PostProcessVS; PixelShader = PS_Grade; }
}



uniform int ScWhich < ui_type = "combo"; ui_items = "Histogram, waveform and vectorscope\0Histogram\0Waveform\0Vectorscope\0"; ui_category = "Scopes"; ui_label = "Show"; > = 0;
uniform int ScWave < ui_type = "combo"; ui_items = "Luma\0RGB parade\0"; ui_category = "Scopes"; ui_label = "Waveform"; > = 0;
uniform float ScSize < ui_type = "slider"; ui_min = 0.5; ui_max = 2.0; ui_step = 0.05; ui_category = "Scopes"; ui_label = "Size"; > = 1.0;
uniform float ScGain < ui_type = "slider"; ui_min = 0.25; ui_max = 4.0; ui_step = 0.05; ui_category = "Scopes"; ui_label = "Trace brightness"; > = 1.0;

texture LWG_Hist { Width = 256; Height = 4; Format = R32U; };
texture LWG_Wave { Width = 768; Height = 256; Format = R32U; };
texture LWG_Vec  { Width = 256; Height = 256; Format = R32U; };
texture LWG_HMax { Width = 1; Height = 1; Format = R32U; };
storage2D<uint> stLWG_Hist { Texture = LWG_Hist; };
storage2D<uint> stLWG_Wave { Texture = LWG_Wave; };
storage2D<uint> stLWG_Vec  { Texture = LWG_Vec; };
storage2D<uint> stLWG_HMax { Texture = LWG_HMax; };
sampler2D<uint> sLWG_Hist { Texture = LWG_Hist; };
sampler2D<uint> sLWG_Wave { Texture = LWG_Wave; };
sampler2D<uint> sLWG_Vec  { Texture = LWG_Vec; };
sampler2D<uint> sLWG_HMax { Texture = LWG_HMax; };

void CS_ScClear(uint3 id : SV_DispatchThreadID)
{
	const int2 p = int2(id.xy);
	tex2Dstore(stLWG_Wave, p, 0u);
	if (p.x < 256) tex2Dstore(stLWG_Vec, p, 0u);
	if (p.x < 256 && p.y < 4) tex2Dstore(stLWG_Hist, p, 0u);
	if (p.x == 0 && p.y == 0) tex2Dstore(stLWG_HMax, p, 0u);
}

groupshared uint gsLWG_Hist[1024];
void CS_ScAccum(uint3 id : SV_DispatchThreadID, uint gi : SV_GroupIndex)
{
	[unroll] for (uint k = 0; k < 4; ++k) gsLWG_Hist[gi * 4 + k] = 0;
	barrier();


	const int2 p = int2(id.x * 2, id.y * 8);
	if (p.x < BUFFER_WIDTH && p.y < BUFFER_HEIGHT)
	{
		const float3 e = saturate(tex2Dfetch(ReShade::BackBuffer, p).rgb);
		const float y = dot(e, float3(0.2126, 0.7152, 0.0722));
		const uint3 b = uint3(e * 255.0 + 0.5);
		const uint by = uint(y * 255.0 + 0.5);
		atomicAdd(gsLWG_Hist[b.r], 4u); atomicAdd(gsLWG_Hist[256 + b.g], 4u); atomicAdd(gsLWG_Hist[512 + b.b], 4u); atomicAdd(gsLWG_Hist[768 + by], 4u);
		if (ScWave == 0)
			atomicAdd(stLWG_Wave, int2(p.x * 768 / BUFFER_WIDTH, 255 - int(by)), 4u);
		else
		{
			const int col = p.x * 256 / BUFFER_WIDTH;
			atomicAdd(stLWG_Wave, int2(col, 255 - int(b.r)), 4u);
			atomicAdd(stLWG_Wave, int2(256 + col, 255 - int(b.g)), 4u);
			atomicAdd(stLWG_Wave, int2(512 + col, 255 - int(b.b)), 4u);
		}
		const float cb = (e.b - y) / 1.8556, cr = (e.r - y) / 1.5748;
		atomicAdd(stLWG_Vec, int2(clamp(int((cb + 0.5) * 255.0 + 0.5), 0, 255), clamp(int((0.5 - cr) * 255.0 + 0.5), 0, 255)), 4u);
	}
	barrier();
	[unroll] for (uint k2 = 0; k2 < 4; ++k2)
	{
		const uint i = gi * 4 + k2, v = gsLWG_Hist[i];
		if (v != 0) atomicAdd(stLWG_Hist, int2(i & 255, i >> 8), v);
	}
}

groupshared uint gsLWG_Max[256];
void CS_ScMax(uint3 id : SV_DispatchThreadID, uint gi : SV_GroupIndex)
{
	const int x = int(gi);
	uint m = 0;
	if (x > 0 && x < 255)
		[unroll] for (int r = 0; r < 4; ++r) m = max(m, tex2Dfetch(sLWG_Hist, int2(x, r)));
	gsLWG_Max[gi] = m;
	barrier();
	[unroll] for (uint s = 128; s > 0; s >>= 1)
	{
		if (gi < s) gsLWG_Max[gi] = max(gsLWG_Max[gi], gsLWG_Max[gi + s]);
		barrier();
	}
	if (gi == 0) tex2Dstore(stLWG_HMax, int2(0, 0), gsLWG_Max[0]);
}


float4 PS_Scopes(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
	const float4 src = tex2Dfetch(ReShade::BackBuffer, int2(pos.xy));
	const float H = floor(0.2 * BUFFER_HEIGHT * ScSize), gap = 10.0, m = 16.0;
	const bool showH = ScWhich == 0 || ScWhich == 1, showW = ScWhich == 0 || ScWhich == 2, showV = ScWhich == 0 || ScWhich == 3;
	const float wH = showH ? floor(1.6 * H) : 0.0, wW = showW ? floor(2.4 * H) : 0.0, wV = showV ? H : 0.0;
	const float y0 = BUFFER_HEIGHT - m - H;
	const float xH = m, xW = xH + (showH ? wH + gap : 0.0), xV = xW + (showW ? wW + gap : 0.0);
	const float py = pos.y - y0;
	if (py < -1.0 || py > H + 1.0) return src;
	const float fy = saturate(py / H);
	float3 o = src.rgb;
	const float norm = log2(1.0 + 48.0 / ScGain);

	if (showH && pos.x >= xH - 1.0 && pos.x < xH + wH + 1.0)
	{
		if (pos.x < xH || pos.x >= xH + wH || py < 0.0 || py >= H) return float4(0.5.xxx, src.a);
		const int bin = int((pos.x - xH) / wH * 256.0);
		const float mx = max(float(tex2Dfetch(sLWG_HMax, int2(0, 0))), 1.0);
		const float lev = 1.0 - fy;
		float3 acc = 0.0;
		acc += (float(tex2Dfetch(sLWG_Hist, int2(bin, 0))) / mx > lev) ? float3(0.9, 0.2, 0.2) : 0.0;
		acc += (float(tex2Dfetch(sLWG_Hist, int2(bin, 1))) / mx > lev) ? float3(0.2, 0.8, 0.2) : 0.0;
		acc += (float(tex2Dfetch(sLWG_Hist, int2(bin, 2))) / mx > lev) ? float3(0.25, 0.35, 1.0) : 0.0;
		const bool lum = float(tex2Dfetch(sLWG_Hist, int2(bin, 3))) / mx > lev;
		o = src.rgb * 0.2 + min(acc, 1.0) * 0.8 + (lum ? 0.15 : 0.0);
		return float4(o, src.a);
	}

	if (showW && pos.x >= xW - 1.0 && pos.x < xW + wW + 1.0)
	{
		if (pos.x < xW || pos.x >= xW + wW || py < 0.0 || py >= H) return float4(0.5.xxx, src.a);
		const int col = int((pos.x - xW) / wW * 768.0), row = int(fy * 256.0);
		const float n = float(tex2Dfetch(sLWG_Wave, int2(col, row)));
		const float t = saturate(log2(1.0 + n) / norm);
		float3 tint = float3(0.85, 0.95, 0.85);
		if (ScWave == 1) tint = col < 256 ? float3(1.0, 0.3, 0.3) : (col < 512 ? float3(0.3, 1.0, 0.3) : float3(0.35, 0.45, 1.0));
		const bool grid = frac(fy * 4.0 + 0.002) < 0.006;
		o = src.rgb * 0.2 + tint * t + (grid ? 0.12 : 0.0);
		return float4(o, src.a);
	}

	if (showV && pos.x >= xV - 1.0 && pos.x < xV + wV + 1.0)
	{
		if (pos.x < xV || pos.x >= xV + wV || py < 0.0 || py >= H) return float4(0.5.xxx, src.a);
		const float2 q = float2((pos.x - xV) / wV, fy);
		const int2 cell = int2(q * 256.0);
		const float n = float(tex2Dfetch(sLWG_Vec, cell));
		const float t = saturate(log2(1.0 + n) / (norm + 2.0));
		const float cb = q.x - 0.5, cr = 0.5 - q.y;
		const float3 hue = saturate(float3(0.55 + 1.5748 * cr, 0.55 - (0.2126 * 1.5748 * cr + 0.0722 * 1.8556 * cb) / 0.7152, 0.55 + 1.8556 * cb));
		const float r = length(float2(cb, cr));
		const float2 skin = float2(cos(radians(123.0)), sin(radians(123.0)));
		const bool line = abs(cb * skin.y - cr * skin.x) < 0.0025 && dot(float2(cb, cr), skin) > 0.0;
		const bool ring = abs(r - 0.375) < 0.002 || abs(r - 0.5) < 0.003 || (abs(cb) < 0.0015 || abs(cr) < 0.0015);
		o = src.rgb * 0.2 + hue * t * 1.2 + (line ? float3(0.5, 0.35, 0.25) : 0.0) + (ring ? 0.1 : 0.0);
		return float4(o, src.a);
	}
	return src;
}

technique Lightwarden_GradeScopes <
	ui_label = "Lightwarden Grade Scopes";
	ui_tooltip = "A histogram, a waveform and a vectorscope of the picture at this point (put it after Lightwarden Grade).";
>
{
	pass Clear  { ComputeShader = CS_ScClear<16, 16>; DispatchSizeX = 48; DispatchSizeY = 16; }
	pass Accum  { ComputeShader = CS_ScAccum<16, 16>; DispatchSizeX = (BUFFER_WIDTH / 2 + 15) / 16; DispatchSizeY = (BUFFER_HEIGHT / 8 + 15) / 16; }
	pass Max    { ComputeShader = CS_ScMax<256, 1>; DispatchSizeX = 1; DispatchSizeY = 1; }
	pass Scopes { VertexShader = PostProcessVS; PixelShader = PS_Scopes; }
}
