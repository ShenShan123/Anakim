# Local physics-informed regression on the critical metrics

These estimators fit the [same K measured supports](critical.md#frozen-protocol) on each topology and kit. They use circuit-specific knowledge of the schematics and their benches. Report them as local adaptation, separately from frozen in-context prediction. They require no new device curves or query simulations.

## How the hybrid chooses a predictor

The **circuit-specific hybrid** chooses one predictor for all five outputs of a circuit. The [selection rule](../scripts/report_precision.py) uses the schematic and the number K of measured support designs. It applies to both ASAP7 and FreePDK3 and never uses query outcomes.

| K per topology and process | `shunt_trim` bandgap | `folded_cascode` OTA | `nested_miller` op-amp and `pmos_input` LDO |
|---|---|---|---|
| 0 | Pretrained joint graph | Pretrained joint graph | Pretrained joint graph |
| 5 or 10 | Local bandgap fit | Fine-tuned joint graph | Fine-tuned joint graph |
| 20, 50 or 100 | Local bandgap fit | Local OTA fit | Fine-tuned joint graph |

The [bandgap fit](#shunt-trimmed-bandgap) models branch currents, the PNP pair and the output clamp. The [OTA fit](#folded-ota) uses transistor width ratios, bias and an approximate phase relation. Each fit uses the same K examples as the [fine-tuned joint graph](precision.md#separate-fine-tuning). At K = 0 the joint graph keeps its pretrained weights.

At K = 100 the hybrid passed [23 of 40 test comparisons](precision.md#test-results). The separate experiment using local fits for **all four** circuits also passed 23, with different errors. The [exploratory follow-up](precision.md#follow-up-experiments) changed only op-amp power and bandgap reference voltage in the hybrid and reached 25. All three results include target-specific fitting.

## Protocol and checks

The [prediction functions](../src/anakim/evaluation/physical.py) take encoded support designs, five supported outcomes in physical units and encoded query designs. Each array contains the three operating conditions of each design. The [critical registry](../src/anakim/dataset/focus.py) defines the order. The fit never receives query outcomes or query masks. An undefined support measurement stays missing. The temperature coefficient contributes once per design at 25 °C.

We used the [fixed herding order](performance/challenge/queries.json) and validation queries for method development. The table shows the number of comparisons reaching both MAPE ≤ 10% and R² ≥ 0.9. The last two columns use the specialized estimators described below.

| K per topology and kit | Width-ratio kernel, all 40 | Folded OTA, 10 | Shunt reference, 10 |
|---:|---:|---:|---:|
| 5 | 0 | 0 | 5 |
| 10 | 2 | 0 | 9 |
| 20 | 3 | 3 | 9 |
| 50 | 10 | 5 | 9 |
| 100 | 12 | 10 | 9 |

The local fits require positive K. At five examples the specialized OTA model had 475.99% median validation MAPE. It extrapolates poorly when the supports miss regions of the bias sweep. At 100 examples the kernel passed six OTA, two bandgap and four LDO comparisons. No op-amp metric passed. Across all 40, median MAPE was 31.10% and median R² was 0.919.

We repeated all 40 kernel fits and 20 specialized fits (circuit, kit and support budget) with only three reordered queries. Every returned estimate matched its original value within 10⁻⁸ relative or 5 × 10⁻¹⁰ absolute tolerance. The [offline checks](../tests/test_physical.py) cover missing crossings, inactive outputs, the loaded high clamp, PTAT scaling, unchanged support labels and query independence. We tried several feature sets, smoothness choices and phase transformations on validation. Borderline validation passes require independent confirmation.

## Width-ratio kernel

Each PVT and metric has its own Matérn-5/2 kernel. Divide each coordinate by its support standard deviation with a 0.1 floor and standardize the response. Fit one length per coordinate and a noise scale by minimizing the negative profile log likelihood plus 0.05 times the sum of squared log parameters. The diagonal has an additional 10⁻⁵ for conditioning. Use the observed transformed mean when fewer than four measurements are available. With no measurements the kernel returns zero. These rules affect prediction only. Every measured nonzero denominator enters MAPE unchanged.

Use log effective widths, including parallel multiplicity. Subtract log tail width from input and mirror widths in the amplifiers and LDO. Add the corresponding bias fraction. Model the log magnitude of transconductance, GBW, dropout and supply power, with a numerical floor of 10⁻²⁴ in normalized units. This favors the expected positive response and can miss sign reversals. Retain signed values for the other targets.

- For the OTA, divide transconductance, GBW and power by the tail size factor and restore that factor at prediction time.
- For the op-amp, contrast drive and tail with sink. Use a tail-to-capacitance factor for GBW and a tail plus four sinks factor for power. The latter approximates the first stage, mirrored middle stage and doubled output sink.
- For the LDO, retain drive and tail widths. Include compensation capacitance relative to input width for load regulation and power.
- For the bandgap, use the product of bias resistance and bias width, branch width and PTAT weight. For power replace PTAT weight with the branch-to-bias ratio and divide out the bias size factor.

## Folded OTA

The [folded schematic](../circuits/ota/folded_cascode/dut.sp) uses a PMOS input pair, NMOS common gates and a PMOS mirror. Let u and v denote log input-to-tail and mirror-to-tail ratios, b the bias fraction and s the supply divided by thermal voltage. The thermal coordinates bs − u and bs − v approximate log current-density contrasts in weak inversion. Add u − v and four smooth knees. For each r in {u, v}, use softplus(bs − r − 0.33s) and softplus(r − bs). Apply the same kernel and output factors to the [clamped transconductance and power](../circuits/ota/shared/tb_dc.sp) and the [gain and GBW](../circuits/ota/shared/tb_ac.sp). This reduced gain MAPE from 12.34% to 7.64% on ASAP7 and from 16.57% to 5.03% on FreePDK3 at K = 100.

The [loop measurement](../circuits/ota/shared/tb_open.sp) has a different operating point from the midrail gain measurement. A dominant pole gives the approximate relation sin(phase margin − 90°) = 1 / loop gain. Build phase features from b, u, v, log GBW and log power per tail size, their difference and their contrasts with u and v. Use the measured quantities for support and the first-stage predictions for queries. Average two phase estimates.

1. Map observed support margins to effective loop gain in dB. Treat missing support crossings as evidence for a latent gain below 0 dB. Fit the kernel on observed margins first. At missing crossings, use its predicted gain as the mean of a Gaussian with 4 dB standard deviation, condition on gain below 0 dB and refit using the conditional means. This is an approximation for an absent crossing. It does not change any released label or mask.
2. Allow two degrees of extra lag by using 88° in the sine relation. Fit the difference between this effective loop gain and the measured open-loop gain in dB. Add the predicted open-loop gain back before inverting the relation.

Floor the sine at 1/60 for the logarithm. Smooth the transition at 0 dB with a 0.25 dB softplus scale and cap the inverse sine argument at 0.99. With fewer than four valid phase examples, fall back to the support mean or 90° if none are measured. Phase R² rose from 0.709 to 0.910 on ASAP7 and from 0.680 to 0.929 on FreePDK3. These two validation passes have limited headroom.

## Shunt-trimmed bandgap

The [compact estimator](../src/anakim/evaluation/shunt.py) uses the [shunt resistor, 1:8 PNP pair, ideal summer and output pole](../circuits/bandgap/shunt_trim/dut.sp). At each PVT, fit 15 parameters by regularized least squares. A fourth-degree polynomial in log(resistance × bias width) models the gate voltage of the diode-connected PMOS. Divide by the bias resistance to obtain current. Scale by the branch-to-bias ratio and account for drain-voltage dependence and the low-voltage knee. The PNP relation starts from the schematic's saturation current, current gain, bandgap and temperature exponent, with fitted voltage and thermal corrections. Ten damped Newton steps balance each branch in log current, including the 500 kΩ shunt on the small leg.

Let E₁ and E₈ be the estimated emitter voltages. The output is 0.4 × [E₁ + kptat × (E₁ − E₈)] limited to the supply rails, then divided by 1.001 for the 10 kΩ series resistance and 10 MΩ load. Power uses the three PMOS currents. Fit power and voltage first and then include both supply sensitivities. The [line slope](../circuits/bandgap/shared/tb_dc.sp) compares nominal supply with a 1% reduction. Approximate [1 kHz PSRR](../circuits/bandgap/shared/tb_ac.sp) by the response to a 100 µV supply reduction, using unity slope on the high clamp before loading. The high-clamp prediction is 20 log₁₀(1.001) ≈ 0.00868 dB.

For the [temperature coefficient](../circuits/bandgap/shared/tb_temp.sp) interpolate the parameters over the twelve points from −40 to 125 °C. A separate support-only fit adjusts the temperature dependence against observed box coefficients. On ASAP7 only the nominal observation uses TT. FreePDK3 uses TT throughout, so corrections vanish at all three measured temperatures and include a localized Gaussian basis near 35 °C. Compute the peak-to-peak voltage divided by the trapezoidal mean and by 165 °C, then multiply by 10⁶. At K = 100 validation MAPE was 0.72% on ASAP7 and 3.43% on FreePDK3.

**ASAP7 reference voltage remains unresolved.** Of 244 nonzero support readings at K = 100, 34 have magnitude below 10⁻¹² V. Validation has 54 such readings among 379 nonzero values, all at −40 °C, with magnitudes from 2.12 × 10⁻²⁷ to 7.46 × 10⁻²⁴ V. Predicting zero for these clamped outputs contributes 14.25 percentage points by itself. The validation result was 14.75% MAPE, 0.999994 R² and 0.217 mV MAE. We kept the physical clamp and all original denominators. The small absolute error does not establish the percentage target.

## Nested-Miller op-amp and PMOS-input LDO

The [op-amp](../circuits/opamp/nested_miller/dut.sp) has one tail and two later stages with current scales related to sink size. For power, remove the log of tail plus four sink sizes. With at least 20 measured examples, fit a fourth-order polynomial in bias fraction by robust least squares. Smooth the residual using a scaled tanh with scale 1.5, then fit the kernel on width ratios, compensation relative to tail, and thermal contrasts for input, mirror and drive. Add the two predictions and the size term before exponentiating. Smaller budgets and the other outputs use the width-ratio kernel above.

The [regulator](../circuits/ldo/pmos_input/dut.sp) uses a PMOS differential pair and a pass device. Alongside the bias fraction, use the log input/tail and mirror/tail ratios, drive and tail sizes. As for the OTA, form thermal bias minus each of the first two log ratios, plus a third contrast against log drive/tail. These eight coordinates define the kernels for log dropout and PSRR. For line regulation also use input/mirror, thermal bias minus log drive, thermal bias plus log tail and three softplus knees relative to 0.3 of nominal supply. Model signed line regulation with asinh scale 0.15. For load regulation and supply power, use the thermal bias, the four log widths, log compensation, thermal bias plus log tail minus log compensation, and the three thermal contrasts. Use an asinh scale of 5 mV for load regulation. Preserve the sign of both regulation quantities on decoding.

We screened thermal contrasts, bias trends, scale choices and kernel inputs on validation. At K = 100, FreePDK3 op-amp power reached 7.25% MAPE and 0.961 R². LDO line regulation reached 1.97% / 0.995 on ASAP7 and 7.66% / 0.983 on FreePDK3. Dynamic load regulation remained difficult. The regulator fit uses five critical metrics at the fixed post-step load and lacks a model of the complete transient response.
