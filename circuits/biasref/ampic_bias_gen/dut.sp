* Adapted from V. Saxena, AMPICBench, CC BY-NC 4.0. See docs/source-audit.md.
.subckt ampic_bias_gen vdd vout1 vss
${prefix}2 vout1 vout1 vss vss ${nmos} ${width}
G3 n0 vss cur='v(vdd,vss)*vb*20u/vd'
G4 vdd vout1 cur='v(vdd,vss)*vb*20u/vd'
${prefix}5 n0 n0 vdd vdd ${pmos} ${mir}
.ends ampic_bias_gen
