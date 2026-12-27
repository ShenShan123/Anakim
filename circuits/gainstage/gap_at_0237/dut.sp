* Analog Circuits SKY130, analogtobi_0237. See docs/source-audit.md.
.subckt gap_at_0237 vdd vin1 vout1 vss
R1 vss vout1 10k
R2 n4 vdd 10k
${prefix}3 vdd n4 vout1 vss ${nmos} ${width}
${prefix}4 n4 vin1 vout1 vss ${nmos} ${mir}
.ends gap_at_0237
