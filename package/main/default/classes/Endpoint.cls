/**
 * Copyright (c) 2027 Beyond The Cloud Sp. z o.o. (BeyondTheCloud.Dev)
 * Licensed under the MIT License (https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/LICENSE)
 *
 * v0.3.0
 *
 * PMD False Positives:
 * - ApexDoc: Variable names are self-documented.
 **/
@SuppressWarnings('PMD.ApexDoc')
global inherited sharing class Endpoint {
    global static Config GetOn(String path) {
        return new CalloutEndpointConfig().methodOn('GET', path);
    }

    global static Config PostOn(String path) {
        return new CalloutEndpointConfig().methodOn('POST', path);
    }

    global static Config PutOn(String path) {
        return new CalloutEndpointConfig().methodOn('PUT', path);
    }

    global static Config PatchOn(String path) {
        return new CalloutEndpointConfig().methodOn('PATCH', path);
    }

    global static Config DeleteOn(String path) {
        return new CalloutEndpointConfig().methodOn('DELETE', path);
    }

    global static Params Params() {
        return new RequestParams();
    }

    global static OrgMock OrgMock(String name) {
        return new OrgMockResponse(name);
    }

    // main

    global interface Definition {
        Callout.Api api();
        Config config();
    }

    // secondary

    global interface Parameterized {
        Params params(Object input);
    }

    global interface OrgMockable {
        List<OrgMock> orgMocks();
    }

    // additional

    global interface Config {
        Config description(String description);
        Config timeout(Integer timeout);
        Config header(String name, String value);
        Config compressed();
        Config clientCertificateName(String certificateName);
        Config requestType(System.Type type);
        Config successResponseType(System.Type type);
        Config errorResponseType(System.Type type);
        Config responseTypeForCode(Integer statusCode, System.Type type);
        Config successCode(Integer statusCode);
        Config successCodes(Set<Integer> statusCodes);
        Config errorCode(Integer statusCode);
        Config errorCodes(Set<Integer> statusCodes);
        Config logAll();
        Config logErrors();
        Config logNothing();
        Config muteExceptions();
        Config mockInSandboxes();
    }

    global interface Params {
        Params path(String name, Object value);
        Params query(String name, Object value);
        Params header(String name, String value);
        Params body(Object body);
        Params bodyAsBlob(Blob body);
        Params bodyDocument(Dom.Document body);
        Params bodyAsForm(Map<String, Object> fields);
    }

    global interface OrgMock {
        OrgMock statusCode(Integer statusCode);
        OrgMock statusCodeOk();
        OrgMock statusCodeCreated();
        OrgMock statusCodeNotFound();
        OrgMock statusCodeInternalServerError();
        OrgMock body(Object body);
        OrgMock header(String name, String value);
        OrgMock throwsException(Exception error);
        OrgMock asDefault();
    }

    // Implementation

    public class CalloutEndpointConfig implements Config {
        public Callout.RequestBuilder builder = new Callout.RequestBuilder();

        private String description;
        public Map<String, System.Type> responseTypeByStatusCode = new Map<String, System.Type>();
        public Map<String, Boolean> isErrorByStatusCode = new Map<String, Boolean>{ '2XX' => false, '3XX' => true, '4XX' => true, '5XX' => true };
        private System.Type requestType;
        public Callout.LogScope logScope;
        public Boolean areExceptionsMuted = false;
        public Boolean isMockedInSandboxes = false;

        public Config description(String description) {
            this.description = description;
            return this;
        }

        public Config timeout(Integer timeout) {
            this.builder.timeout.set(timeout);
            return this;
        }

        private Config methodOn(String method, String path) {
            this.builder.method.set(method);
            this.builder.endpoint.path(path);
            return this;
        }

        public Config header(String name, String value) {
            this.builder.headers.set(name, value);
            return this;
        }

        public Config compressed() {
            this.builder.compression.compressed();
            return this;
        }

        public Config clientCertificateName(String certificateName) {
            this.builder.clientCertificate.set(certificateName);
            return this;
        }

        public Config successResponseType(System.Type type) {
            this.responseTypeByStatusCode.put('2XX', type);
            return this;
        }

        public Config errorResponseType(System.Type type) {
            this.responseTypeByStatusCode.put('3XX', type);
            this.responseTypeByStatusCode.put('4XX', type);
            this.responseTypeByStatusCode.put('5XX', type);
            return this;
        }

        public Config responseTypeForCode(Integer statusCode, System.Type type) {
            this.responseTypeByStatusCode.put(String.valueOf(statusCode), type);
            return this;
        }

        public Config successCode(Integer statusCode) {
            this.isErrorByStatusCode.put(String.valueOf(statusCode), false);
            return this;
        }

        public Config successCodes(Set<Integer> statusCodes) {
            for (Integer statusCode : statusCodes) {
                this.successCode(statusCode);
            }

            return this;
        }

        public Config errorCode(Integer statusCode) {
            this.isErrorByStatusCode.put(String.valueOf(statusCode), true);
            return this;
        }

        public Config errorCodes(Set<Integer> statusCodes) {
            for (Integer statusCode : statusCodes) {
                this.errorCode(statusCode);
            }

            return this;
        }

        public Config requestType(System.Type type) {
            this.requestType = type;
            return this;
        }

        public Config logAll() {
            return logScope(Callout.LogScope.ALL);
        }

        public Config logErrors() {
            return logScope(Callout.LogScope.ERRORS);
        }

        public Config logNothing() {
            return logScope(Callout.LogScope.NOTHING);
        }

        private Config logScope(Callout.LogScope scope) {
            this.logScope = scope;
            return this;
        }

        public Config muteExceptions() {
            this.areExceptionsMuted = true;
            return this;
        }

        public Config mockInSandboxes() {
            this.isMockedInSandboxes = true;
            return this;
        }
    }

    public class RequestParams implements Params {
        public Callout.RequestBuilder builder = new Callout.RequestBuilder();

        public Params path(String name, Object value) {
            this.builder.endpoint.pathParam(name, value);
            return this;
        }

        public Params query(String name, Object value) {
            this.builder.endpoint.queryParam(name, value);
            return this;
        }

        public Params header(String name, String value) {
            this.builder.headers.set(name, value);
            return this;
        }

        public Params body(Object body) {
            this.builder.body.set(body == null || body instanceof String ? body : JSON.serialize(body));
            return this;
        }

        public Params bodyAsBlob(Blob body) {
            this.builder.body.set(body);
            return this;
        }

        public Params bodyDocument(Dom.Document body) {
            this.builder.body.set(body);
            return this;
        }

        public Params bodyAsForm(Map<String, Object> fields) {
            List<String> formFields = new List<String>();

            for (String name : (fields ?? new Map<String, Object>()).keySet()) {
                Object value = fields.get(name);

                if (value != null) {
                    formFields.add(urlEncode(name) + '=' + urlEncode(value));
                }
            }

            return body(String.join(formFields, '&'));
        }

        private String urlEncode(Object value) {
            String text = String.valueOf(value);

            if (value instanceof Date) {
                text = String.valueOf((Date) value);
            } else if (value instanceof Datetime) {
                text = ((Datetime) value).formatGmt('yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'');
            } else if (value instanceof Decimal) {
                text = ((Decimal) value).toPlainString();
            }

            return EncodingUtil.urlEncode(text, 'UTF-8');
        }
    }

    public class OrgMockResponse implements OrgMock {
        private String name;
        public Boolean isDefault = false;
        private Exception exceptionToThrow;
        private HttpResponse mockedResponse = new HttpResponse();

        public OrgMockResponse(String name) {
            this.name = name;
            this.statusCodeOk();
        }

        public OrgMock statusCode(Integer statusCode) {
            this.mockedResponse.setStatusCode(statusCode);
            return this;
        }

        public OrgMock statusCodeOk() {
            return this.statusCode(200);
        }

        public OrgMock statusCodeCreated() {
            return this.statusCode(201);
        }

        public OrgMock statusCodeNotFound() {
            return this.statusCode(404);
        }

        public OrgMock statusCodeInternalServerError() {
            return this.statusCode(500);
        }

        public OrgMock body(Object body) {
            this.mockedResponse.setBody(body instanceof String ? (String) body : JSON.serialize(body));
            return this;
        }

        public OrgMock header(String name, String value) {
            this.mockedResponse.setHeader(name, value);
            return this;
        }

        public OrgMock throwsException(Exception error) {
            this.exceptionToThrow = error;
            return this;
        }

        public OrgMock asDefault() {
            this.isDefault = true;
            return this;
        }

        public HttpResponse respond() {
            if (this.exceptionToThrow != null) {
                throw this.exceptionToThrow;
            }

            return this.mockedResponse;
        }
    }
}
