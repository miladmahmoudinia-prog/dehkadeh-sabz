The local browser bundle exposes only the Supabase Auth client used by cloud.js.
To reproduce it in an empty temporary directory, copy the resulting auth.js and
the license from node_modules/@supabase/auth-js/LICENSE into vendor after running

```sh
npm install --save-exact @supabase/auth-js@2.120.0 esbuild@0.28.2
echo "import {AuthClient} from '@supabase/auth-js'; window.GilehAuth = AuthClient" > sdk.js
./node_modules/.bin/esbuild sdk.js --bundle --platform=browser --minify --outfile=auth.js
```
