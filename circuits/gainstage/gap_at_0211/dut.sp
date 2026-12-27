* Analog Circuits SKY130, analogtobi_0211. See docs/source-audit.md.
.subckt gap_at_0211 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vss vss ${nmos} ${width}
R2 vss vin1 10k
R3 vout1 vdd 10k
${prefix}4 vin1 vb1 vout1 vdd ${pmos} ${mir}
.ends gap_at_0211
