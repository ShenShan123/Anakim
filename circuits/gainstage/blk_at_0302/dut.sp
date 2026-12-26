* Adapted from Analog Circuits SKY130. analogtobi_0302, core. See docs/blocks.md.
.subckt blk_at_0302 ib1 vdd vin1 vout1 vss
${prefix}1 vout1 ib1 n5 vss ${nmos} ${width}
${prefix}2 n5 vin1 vss vss ${nmos} ${width}
R3 vdd vout1 10k
${prefix}4 ib1 n5 vdd vdd ${pmos} ${mir}
.ends blk_at_0302
