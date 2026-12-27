* Adapted from AICircuit. See docs/source-audit.md.
.subckt ai_transmitter sel a b op om vdd vss
${prefix}vn9 vnet2 vnet11 vss vss ${nmos} ${mir} M=8
${prefix}vn8 vdd b vnet2 vss ${nmos} ${width} M=8
${prefix}vn7 vnet1 vnet11 vss vss ${nmos} ${mir} M=8
${prefix}vn6 vdd a vnet1 vss ${nmos} ${width} M=8
${prefix}vn5 vnet11 vnet11 vss vss ${nmos} ${mir} M=8
${prefix}vn4 vnet3 vnet11 vss vss ${nmos} ${mir} M=8
${prefix}vn3 sel b sel vss ${nmos} ${mir} M=8
${prefix}vn2 sel a sel vss ${nmos} ${mir} M=8
${prefix}vn1 a b vnet3 vss ${nmos} ${width} M=8
${prefix}vn0 b a vnet3 vss ${nmos} ${width} M=8
Cv1 vdd b 1p
Cv0 vdd a 1p
Rv1 vdd b 10k
Rv0 vdd a 10k
RLv1 vdd wLv1 1
Lv1 wLv1 b 20n
RLv0 vdd wLv0 1
Lv0 wLv0 a 20n
Gvi0 vdd vnet11 cur='vb*200u'
Cv3 vnet2 tm 1p
Cv2 tp vnet1 1p
Cmatchp tp pp 10p
Rmatchp tp vss 10k
Rdcp pp vss 25
Cmatchm tm pm 10p
Rmatchm tm vss 10k
Rdcm pm vss 25
Vg bg vss 'vd*vb'
Vcas cas vss 'vd*0.82'
${prefix}pn7 pnet16 cas pnet14 vss ${nmos} ${mir} M=8
${prefix}pn6 pnet13 pnet10 vss vss ${nmos} ${mir} M=8
${prefix}pn5 pnet15 cas pnet12 vss ${nmos} ${mir} M=8
${prefix}pn4 pnet11 pnet9 vss vss ${nmos} ${mir} M=8
${prefix}pn3 pnet8 cas pnet6 vss ${nmos} ${width} M=8
${prefix}pn2 pnet5 pnet2 vss vss ${nmos} ${width} M=8
${prefix}pn1 pnet7 cas pnet4 vss ${nmos} ${width} M=8
${prefix}pn0 pnet3 pnet1 vss vss ${nmos} ${width} M=8
RLp15 om wLp15 50
Lp15 wLp15 pnet22 10n
RLp14 op wLp14 50
Lp14 wLp14 pnet17 10n
RLp13 pm wLp13 50
Lp13 wLp13 pnet18 10n
RLp12 pp wLp12 50
Lp12 wLp12 pnet19 10n
RLp11 pnet16 wLp11 50
Lp11 wLp11 vdd 10n
RLp10 pnet15 wLp10 50
Lp10 wLp10 vdd 10n
RLp9 pnet13 wLp9 50
Lp9 wLp9 pnet14 1n
RLp8 pnet11 wLp8 50
Lp8 wLp8 pnet12 1n
RLp7 pnet10 wLp7 50
Lp7 wLp7 bg 10n
RLp6 pnet9 wLp6 50
Lp6 wLp6 bg 10n
RLp5 pnet8 wLp5 50
Lp5 wLp5 vdd 10n
RLp4 pnet7 wLp4 50
Lp4 wLp4 vdd 10n
RLp3 pnet5 wLp3 50
Lp3 wLp3 pnet6 1n
RLp2 pnet3 wLp2 50
Lp2 wLp2 pnet4 1n
RLp1 pnet2 wLp1 50
Lp1 wLp1 bg 10n
RLp0 pnet1 wLp0 50
Lp0 wLp0 bg 10n
Rp0 pnet19 pnet18 1
Rp1 pnet17 pnet22 1
Kp5 Lp11 Lp15 0.88
Kp4 Lp10 Lp14 0.88
Kp3 Lp5 Lp7 0.88
Kp2 Lp4 Lp6 0.88
Kp1 Lp13 Lp1 0.88
Kp0 Lp12 Lp0 0.88
Cdrain7 pnet7 vss 2p
Cdrain8 pnet8 vss 2p
Cdrain15 pnet15 vss 2p
Cdrain16 pnet16 vss 2p
.ends ai_transmitter
