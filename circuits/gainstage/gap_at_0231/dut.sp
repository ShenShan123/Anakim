* Analog Circuits SKY130, analogtobi_0231. See docs/source-audit.md.
.subckt gap_at_0231 vb1 vdd vin1 vout1 vss
R1 vout1 vdd 10k
C2 n5 vss 1p
C3 vss n5 1p
${prefix}4 vin1 n5 vss vss ${nmos} ${width}
${prefix}5 vout1 vb1 vin1 vss ${nmos} ${mir}
.ends gap_at_0231
