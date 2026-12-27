* Analog Circuits SKY130, analogtobi_0020. See docs/source-audit.md.
.subckt gap_at_0020 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 vss vss ${nmos} ${width}
${prefix}2 vdd vin1 vout1 vss ${nmos} ${mir}
R3 vout1 vss 10k
.ends gap_at_0020
