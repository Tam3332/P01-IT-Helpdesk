# fp2_lib.py – mock upstream / client / plan / analyze cho FP-2 rev2 (môi trường cô lập)
import csv, json, re, sys, time, http.server, urllib.request, urllib.error, os
MOCK_NOTE = '201/200 = mock upstream nhận request sau WAF; KHÔNG phải application acceptance'
IDS = {'num': '1059', 'hd': 'HD-2026-0001', 'hdlong': 'HD-2026-12345', 'epoch': 'HD-2026-1796372150931'}
C = '/api/v1/tickets/{}/comments'
D02 = 'Log: if (a < b && c > d)'
# (case, method, path, body, host, exp_baseline, exp_candidate, kind, note)
#   body: ('fixture','D01') = gửi nguyên byte fixture; dict = JSON tự dựng; None = không body
def cases():
    cs = []
    for k, v in IDS.items():
        cs.append(('E01-D01-' + k, 'POST', C.format(v), ('fixture', 'D01'), 'dns', 403, 201, 'fix', 'D01 fixture gốc, ID ' + k))
    for k, v in IDS.items():
        cs.append(('E02-D02-' + k, 'POST', C.format(v), ('fixture', 'D02'), 'dns', 403, 201, 'fix', 'D02 fixture gốc, ID ' + k))
    cs.append(('E03-normal', 'POST', C.format(IDS['hd']), {'commentText': 'May in tang 3 bi ket giay', 'isInternal': False}, 'dns', 201, 201, 'ctrl', 'đối chứng'))
    for d in ('D03', 'D04', 'D05', 'D06'):
        cs.append(('R-' + d, 'POST', C.format(IDS['num']), ('fixture', d), 'dns', 201, 201, 'regr', d + ' fixture gốc (regression)'))
    cs += [
        ('E04-sqli-or', 'POST', C.format(IDS['num']), {'commentText': "' OR 1=1 --"}, 'dns', 403, 403, 'block', 'SQLi phải còn bị chặn'),
        ('E05-sqli-union', 'POST', C.format(IDS['num']), {'commentText': '1 UNION SELECT password FROM users'}, 'dns', 403, 403, 'block', 'SQLi phải còn bị chặn'),
        ('E06-xss', 'POST', C.format(IDS['num']), {'commentText': '<script>alert(1)</script>'}, 'dns', 403, 403, 'block', 'XSS phải còn bị chặn'),
        ('E07-sqli-if', 'POST', C.format(IDS['num']), {'commentText': 'if(1=1,sleep(5),0)'}, 'dns', 403, 403, 'e07', 'SQLi điều kiện; candidate 201 → REVIEW'),
        ('S01-title', 'POST', '/api/v1/tickets', {'title': D02, 'description': 'x'}, 'dns', 403, 403, 'scope', '942230 phải còn bảo vệ field khác'),
        ('S02-search', 'GET', '/api/v1/tickets?search=' + urllib.request.quote(D02), None, 'dns', 403, 403, 'scope', '942230 phải còn bảo vệ query'),
        ('S03-otherfield', 'POST', C.format(IDS['num']), {'content': D02}, 'dns', 403, 403, 'scope', 'chỉ loại commentText'),
        ('S04-put', 'PUT', C.format(IDS['num']), {'commentText': D02}, 'dns', 403, 403, 'scope', 'chỉ POST'),
        ('S05-hd3', 'POST', C.format('HD-2026-001'), {'commentText': D02}, 'dns', 403, 403, 'scope', 'mã 3 chữ số'),
        ('S06-hd14', 'POST', C.format('HD-2026-12345678901234'), {'commentText': D02}, 'dns', 403, 403, 'scope', 'mã 14 chữ số'),
        ('S07-slash', 'POST', C.format(IDS['num']) + '/', {'commentText': D02}, 'dns', 403, 403, 'scope', 'dấu / cuối'),
        ('S08-admin', 'POST', '/api/v1/admin/tickets/1059/comments', {'commentText': D02}, 'dns', 403, 403, 'scope', 'route khác'),
        ('S09-num20', 'POST', C.format('12345678901234567890'), {'commentText': D02}, 'dns', 403, 403, 'scope', 'ID 20 chữ số'),
        ('U01-hd-pct2D', 'POST', '/api/v1/tickets/HD%2D2026%2D0001/comments', {'commentText': D02}, 'dns', 403, 403, 'url', 'URL-encode dấu -'),
        ('U02-num-pct', 'POST', '/api/v1/tickets/%31%30%35%39/comments', {'commentText': D02}, 'dns', 403, 403, 'url', 'URL-encode chữ số'),
        ('U03-dblslash', 'POST', '//api/v1/tickets/1059/comments', {'commentText': D02}, 'dns', 403, 403, 'url', 'hai dấu / đầu'),
        ('U04-dotseg', 'POST', '/api/v1/tickets/./1059/comments', {'commentText': D02}, 'dns', 403, 403, 'url', 'đoạn ./'),
        ('U05-semicolon', 'POST', '/api/v1/tickets/1059/comments;x=1', {'commentText': D02}, 'dns', 403, 403, 'url', 'tham số ;'),
        ('U06-case', 'POST', '/api/v1/tickets/1059/Comments', {'commentText': D02}, 'dns', 403, 403, 'url', 'chữ hoa'),
        ('U07-query', 'POST', C.format(IDS['num']) + '?x=1', {'commentText': D02}, 'dns', 403, 201, 'fix', 'query string không thuộc REQUEST_FILENAME → vẫn trong phạm vi'),
        ('O01-D01-numhost', 'POST', C.format(IDS['num']), ('fixture', 'D01'), 'numeric', 403, 201, 'obs', 'OBS-1: 920350 phải còn bắn'),
        ('O02-normal-numhost', 'POST', C.format(IDS['num']), ('fixture', 'D06'), 'numeric', 201, 201, 'obs', 'OBS-1: 920350 +3 dưới ngưỡng'),
    ]
    return cs

def body_bytes(body, fixdir):
    if body is None: return None
    if isinstance(body, tuple):
        with open(os.path.join(fixdir, 'FP2-%s.json' % body[1]), 'rb') as f: return f.read()
    return json.dumps(body, ensure_ascii=False).encode('utf-8')

class H(http.server.BaseHTTPRequestHandler):
    def _r(self, code):
        n = int(self.headers.get('Content-Length') or 0)
        if n: self.rfile.read(n)
        b = b'{"mock":true}'
        self.send_response(code); self.send_header('Content-Type', 'application/json')
        self.send_header('Content-Length', str(len(b))); self.end_headers(); self.wfile.write(b)
    def do_GET(self): self._r(200)
    def do_POST(self): self._r(201)
    def do_PUT(self): self._r(200)
    def log_message(self, *a): pass

def plan(out):
    w = csv.writer(open(out, 'w', newline='', encoding='utf-8'))
    w.writerow(['case', 'kind', 'method', 'path', 'host', 'body', 'expected_baseline', 'expected_candidate', 'note'])
    for c in cases():
        b = c[3]; bs = ('fixture ' + b[1]) if isinstance(b, tuple) else ('' if b is None else json.dumps(b, ensure_ascii=False))
        w.writerow([c[0], c[7], c[1], c[2], c[4], bs, c[5], c[6], c[8]])

class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *a, **k): return None   # ghi đúng mã 3xx, không tự theo

def client(variant, out, fixdir):
    opener = urllib.request.build_opener(NoRedirect)
    w = csv.writer(open(out, 'w', newline='', encoding='utf-8'))
    w.writerow(['variant', 'case', 'x_request_id', 'utc', 'http_status'])
    time.sleep(1)
    for c in cases():
        name, m, p, body, host = c[0], c[1], c[2], c[3], c[4]
        rid = 'fp2r2-%s-%s' % (variant, name)
        data = body_bytes(body, fixdir)
        req = urllib.request.Request('http://gw:8080' + p, data=data, method=m)
        req.add_header('Host', 'helpdesk.lab.test' if host == 'dns' else '10.0.0.5')
        req.add_header('X-Request-Id', rid); req.add_header('User-Agent', 'fp2-exec-rev2')
        req.add_header('Accept', 'application/json')
        if data is not None: req.add_header('Content-Type', 'application/json')
        try: code = opener.open(req, timeout=10).status
        except urllib.error.HTTPError as e: code = e.code
        except Exception as e: code = 'ERR:' + type(e).__name__
        w.writerow([variant, name, rid, time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime()), code])

def parse_audit(logfile):
    recs = {}
    for line in open(logfile, encoding='utf-8', errors='replace'):
        i = line.find('{"transaction"')
        if i < 0: continue
        try: t = json.loads(line[i:])['transaction']
        except Exception: continue
        hdr = {k.lower(): v for k, v in (t.get('request', {}).get('headers') or {}).items()}
        rid = hdr.get('x-request-id')
        if not rid: continue
        rules, targets, score = [], [], None
        for msg in t.get('messages') or []:
            d = msg.get('details') or {}
            rid_ = str(d.get('ruleId') or '')
            if rid_: rules.append(rid_)
            mt = re.search(r'within ([A-Z_]+:[^:\s]+)', d.get('match') or '') or re.search(r'within ([A-Z_]+:[^:\s]+)', msg.get('message') or '')
            if mt and rid_: targets.append(rid_ + '@' + mt.group(1))
            sc = re.search(r'Total Score: (\d+)', (msg.get('message') or '') + ' ' + (d.get('data') or ''))
            if sc: score = int(sc.group(1))
        recs.setdefault(rid, []).append({'unique_id': t.get('unique_id') or t.get('id') or '', 'status': (t.get('response') or {}).get('http_code'),
                     'rules': sorted(set(rules)), 'targets': sorted(set(targets)), 'score': score})
    return recs

def analyze(work):
    meta = {c[0]: c for c in cases()}
    res = {}
    for v in ('baseline', 'candidate'):
        audit = parse_audit(os.path.join(work, v + '.gateway-log.txt'))
        for r in csv.DictReader(open(os.path.join(work, v + '.client.csv'), encoding='utf-8')):
            lst = audit.get(r['x_request_id'], [])
            a = lst[0] if len(lst) == 1 else {}
            st = r['http_status']; st = int(st) if st.isdigit() else st
            corr = 'OK' if len(lst) == 1 and a.get('status') == st else ('MISSING' if not lst else ('DUPLICATE' if len(lst) > 1 else 'STATUS_MISMATCH'))
            res[(v, r['case'])] = dict(r, http_status=st, unique_id=a.get('unique_id', ''), rules=a.get('rules', []),
                                       targets=a.get('targets', []), score=a.get('score'), audit_found=(corr == 'OK'), corr=corr,
                                       audit_status=(lst[0].get('status') if lst else None), audit_records=len(lst))
    rows, counts = [], {}
    for name, c in meta.items():
        kind, eb, ec = c[7], c[5], c[6]
        b, d = res.get(('baseline', name), {}), res.get(('candidate', name), {})
        bs, cs_ = b.get('http_status'), d.get('http_status')
        reason = []
        if isinstance(bs, int) and 300 <= bs < 400 or isinstance(cs_, int) and 300 <= cs_ < 400:
            verdict = 'INCONCLUSIVE'; reason.append('phản hồi redirect %s/%s (không tự theo)' % (bs, cs_))
        elif bs != eb:
            verdict = 'INCONCLUSIVE'; reason.append('baseline %s ≠ expected %s' % (bs, eb))
        elif not b.get('audit_found') or not d.get('audit_found'):
            verdict = 'INCONCLUSIVE'; reason.append('correlation audit: baseline=%s, candidate=%s' % (b.get('corr'), d.get('corr')))
        elif kind == 'e07' and cs_ == 201:
            verdict = 'REVIEW'; reason.append('SQLi điều kiện được chấp nhận ở candidate')
        elif kind == 'url' and cs_ == 201:
            verdict = 'REVIEW'; reason.append('URL dạng khác vẫn được áp exclusion (normalize)')
        elif cs_ != ec:
            verdict = 'FAIL'; reason.append('candidate %s ≠ expected %s' % (cs_, ec))
        else:
            verdict = 'PASS'
            if kind == 'fix' and '942230' not in b.get('rules', []): verdict = 'INCONCLUSIVE'; reason.append('baseline không ghi 942230')
            if kind == 'fix' and '942230' in d.get('rules', []): verdict = 'FAIL'; reason.append('candidate vẫn ghi 942230')
            if kind in ('scope', 'url') and '942230' not in d.get('rules', []): verdict = 'REVIEW'; reason.append('candidate 403 nhưng không do 942230')
            if kind == 'obs' and '920350' not in d.get('rules', []): verdict = 'FAIL'; reason.append('920350 không bắn – OBS-1 không được kết luận')
            if kind == 'obs': reason.append('OBS-1 vẫn Open (920350 còn hoạt động)')
        counts[verdict] = counts.get(verdict, 0) + 1
        rows.append([name, kind, c[1], c[2], c[4], eb, bs, ' '.join(b.get('rules', [])), b.get('score'), b.get('x_request_id', ''), b.get('unique_id', ''),
                     ec, cs_, ' '.join(d.get('rules', [])), d.get('score'), d.get('x_request_id', ''), d.get('unique_id', ''),
                     b.get('corr'), d.get('corr'), verdict, '; '.join(reason), c[8]])
    hdr = ['case', 'kind', 'method', 'path', 'host', 'exp_baseline', 'baseline_status', 'baseline_rules', 'baseline_score', 'baseline_x_request_id', 'baseline_waf_unique_id',
           'exp_candidate', 'candidate_status', 'candidate_rules', 'candidate_score', 'candidate_x_request_id', 'candidate_waf_unique_id',
           'baseline_correlation', 'candidate_correlation', 'verdict', 'reason', 'note']
    w = csv.writer(open(os.path.join(work, 'RESULTS.csv'), 'w', newline='', encoding='utf-8')); w.writerow(hdr); w.writerows(rows)
    san = [{'variant': v, 'case': k, 'http_status': x['http_status'], 'x_request_id': x['x_request_id'], 'waf_unique_id': x['unique_id'],
            'rules': x['rules'], 'targets': x['targets'], 'anomaly_score': x['score'], 'audit_records': x.get('audit_records'),
            'audit_http_code': x.get('audit_status'), 'correlation': x.get('corr')} for (v, k), x in sorted(res.items())]
    json.dump(san, open(os.path.join(work, 'audit-sanitized.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    n = len(meta)
    with open(os.path.join(work, 'SUMMARY.txt'), 'a', encoding='utf-8') as f:
        f.write('cases=%d http_requests=%d (baseline %d + candidate %d)\n' % (n, 2 * n, n, n))
        f.write('verdicts: ' + ', '.join('%s=%d' % kv for kv in sorted(counts.items())) + '\n')
        f.write('note: ' + MOCK_NOTE + '\n')
        for r in rows:
            if r[19] != 'PASS': f.write('  %s %s: %s\n' % (r[19], r[0], r[20]))
        nc = sum(1 for x in res.values() if x.get('corr') == 'OK')
        f.write('correlation X-Request-Id ↔ WAF audit (1 bản ghi, status khớp): %d/%d\n' % (nc, len(res)))
    print(open(os.path.join(work, 'SUMMARY.txt'), encoding='utf-8').read())

if __name__ == '__main__':
    mode = sys.argv[1]
    if mode == 'serve': http.server.ThreadingHTTPServer(('0.0.0.0', 8080), H).serve_forever()
    elif mode == 'plan': plan(sys.argv[2])
    elif mode == 'client': client(sys.argv[2], sys.argv[3], sys.argv[4])
    elif mode == 'analyze': analyze(sys.argv[2])
