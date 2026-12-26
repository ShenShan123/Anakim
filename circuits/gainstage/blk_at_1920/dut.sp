* Adapted from Analog Circuits SKY130. analogtobi_1920, core. See docs/blocks.md.
.subckt blk_at_1920 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n9 vss ${nmos} ${width}
${prefix}2 n6 vin2 n9 vss ${nmos} ${width}
${prefix}3 n9 n7 vss vss ${nmos} ${width}
${prefix}4 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n6 n7 vss vss ${nmos} ${width}
${prefix}7 n7 n7 vss vss ${nmos} ${width}
${prefix}8 n10 n8 vss vss ${nmos} ${width}
${prefix}9 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n10 vdd vdd ${pmos} ${mir}
${prefix}11 n10 n10 vdd vdd ${pmos} ${mir}
R12 n5 vss 10k
R13 vdd n8 10k
${prefix}14 n8 n8 n5 vss ${nmos} ${width}
.ends blk_at_1920
