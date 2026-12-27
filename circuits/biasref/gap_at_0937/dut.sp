* Analog Circuits SKY130, analogtobi_0937. See docs/source-audit.md.
.subckt gap_at_0937 vdd vout1 vss
${prefix}1 vout1 vout1 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 vout1 vss vss ${nmos} ${width}
.ends gap_at_0937
