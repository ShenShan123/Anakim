* Adapted from Analog Circuits SKY130. analogtobi_0706, core. See docs/blocks.md.
.subckt blk_at_0706 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vss vss ${nmos} ${width}
${prefix}2 vout1 vb1 vdd vdd ${pmos} ${mir}
C3 n5 vout1 1p
R4 vin1 n5 10k
.ends blk_at_0706
