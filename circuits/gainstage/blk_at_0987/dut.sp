* Adapted from Analog Circuits SKY130. analogtobi_0987, core. See docs/blocks.md.
.subckt blk_at_0987 vdd vin1 vin2 vout1 vss
${prefix}1 n6 vin1 n5 vdd ${pmos} ${mir}
${prefix}2 n10 vin2 n5 vdd ${pmos} ${mir}
${prefix}3 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n5 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n7 vss n6 vss ${nmos} ${width}
${prefix}7 n7 vdd n6 vss ${nmos} ${width}
${prefix}8 vout1 n6 vss vss ${nmos} ${width}
${prefix}9 n6 n10 vss vss ${nmos} ${width}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
R11 n9 vss 10k
C12 vout1 vss 1p
C13 vout1 n7 1p
.ends blk_at_0987
