* Adapted from Analog Circuits SKY130. analogtobi_0960, core. See docs/blocks.md.
.subckt blk_at_0960 vdd vin1 vout1 vss
${prefix}1 vout1 n4 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 n4 vss vss ${nmos} ${width}
R3 vout1 vss 10k
R4 n4 vin1 10k
R5 vout1 n4 10k
C6 vout1 vss 1p
.ends blk_at_0960
