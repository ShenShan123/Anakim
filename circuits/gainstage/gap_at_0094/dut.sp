* Analog Circuits SKY130, analogtobi_0094. See docs/source-audit.md.
.subckt gap_at_0094 vb1 vdd vin1 vin2 vout1 vout2 vss
R1 vout2 vdd 10k
R2 vout1 vdd 10k
R3 n7 vout1 10k
${prefix}4 vout2 vin2 n7 vss ${nmos} ${width}
${prefix}5 vout1 vin1 n7 vss ${nmos} ${mir}
${prefix}6 n7 vb1 vss vss ${nmos} ${mir}
.ends gap_at_0094
