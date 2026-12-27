* Analog Circuits SKY130, analogtobi_0017. See docs/source-audit.md.
.subckt gap_at_0017 vdd vin1 vout1 vss
R1 vout1 vss 10k
R2 vdd n4 10k
${prefix}3 n4 vin1 vss vss ${nmos} ${width}
${prefix}4 vdd n4 vout1 vss ${nmos} ${mir}
.ends gap_at_0017
