* Analog Circuits SKY130, analogtobi_0220. See docs/source-audit.md.
.subckt gap_at_0220 vb1 vdd vin1 vin2 vout1 vout2 vss
R1 vout2 vdd 10k
R2 vout1 vdd 10k
R3 n9 n7 10k
R4 n7 n8 10k
${prefix}5 n7 vb1 vss vss ${nmos} ${width}
${prefix}6 vout2 vin2 n9 vss ${nmos} ${mir}
${prefix}7 vout1 vin1 n8 vss ${nmos} ${mir}
.ends gap_at_0220
