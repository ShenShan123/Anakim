* Adapted from Analog Circuits SKY130. analogtobi_0317, core. See docs/blocks.md.
.subckt blk_at_0317 ib1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n8 vin2 ib1 vss ${nmos} ${width}
${prefix}2 n7 vin1 ib1 vss ${nmos} ${width}
${prefix}3 vout1 n9 vss vss ${nmos} ${width}
${prefix}4 vout2 n9 vss vss ${nmos} ${width}
R5 vout2 n9 10k
R6 n9 vout1 10k
R7 n8 n10 10k
R8 n10 n7 10k
${prefix}9 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n10 vdd vdd ${pmos} ${mir}
${prefix}11 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}12 vout2 n8 vdd vdd ${pmos} ${mir}
.ends blk_at_0317
