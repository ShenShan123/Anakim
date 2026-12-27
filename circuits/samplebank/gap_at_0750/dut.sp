* Analog Circuits SKY130, analogtobi_0750. See docs/source-audit.md.
.subckt gap_at_0750 vclk1 vdd vin1 vout1 vss
C1 n5 vss 1p
${prefix}2 vdd n5 vout1 vss ${nmos} ${width}
${prefix}3 vin1 vclk1 n5 vss ${nmos} ${mir}
R4 vout1 vss 10k
.ends gap_at_0750
