* Analog Circuits SKY130, analogtobi_0112. See docs/source-audit.md.
.subckt gap_at_0112 vdd vout1 vss
${prefix}1 n4 n4 vss vss ${nmos} ${width}
${prefix}2 vout1 n3 n4 vss ${nmos} ${mir}
R3 vdd n3 10k
R4 n3 vout1 10k
.ends gap_at_0112
