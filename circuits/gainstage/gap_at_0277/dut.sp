* Analog Circuits SKY130, analogtobi_0277. See docs/source-audit.md.
.subckt gap_at_0277 vdd vin1 vout1 vss
R1 n4 vout1 10k
R2 n4 vss 10k
R3 n5 vout1 10k
R4 vdd vout1 10k
R5 vdd n5 10k
${prefix}6 vout1 n5 vss vss ${nmos} ${width}
${prefix}7 n5 vin1 n4 vss ${nmos} ${mir}
.ends gap_at_0277
